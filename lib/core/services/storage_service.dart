import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'package:code_way/core/config/imagekit_config.dart';
import 'package:code_way/core/models/storage_file_ref.dart';

class StorageValidationException implements Exception {
  final String message;
  const StorageValidationException(this.message);

  @override
  String toString() => message;
}

class MediaOperationException implements Exception {
  final String message;
  const MediaOperationException(this.message);

  @override
  String toString() => message;
}

class ReplaceMediaResult {
  final StorageFileRef newRef;
  final String? oldCleanupWarning;

  const ReplaceMediaResult({
    required this.newRef,
    this.oldCleanupWarning,
  });
}

class BackendHealthStatus {
  final bool healthy;
  final String message;

  const BackendHealthStatus({
    required this.healthy,
    required this.message,
  });
}

/// Authenticated media service using ImageKit via the secure backend
/// (with legacy Firebase Storage delete fallback for pre-migration assets).
class StorageService {
  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;
  final FirebaseStorage? _storage;
  final http.Client _httpClient;
  final String? _backendBaseUrlOverride;
  final Future<String?> Function()? _idTokenProvider;

  static const int maxImageBytes = 5 * 1024 * 1024; // 5 MB
  static const int maxPdfBytes = 10 * 1024 * 1024; // 10 MB

  static const Map<String, String> _allowedImageTypes = {
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'webp': 'image/webp',
    'gif': 'image/gif',
  };

  StorageService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    http.Client? httpClient,
    String? backendBaseUrl,
    Future<String?> Function()? idTokenProvider,
  })  : _auth = auth,
        _firestore = firestore,
        _storage = storage,
        _httpClient = httpClient ?? http.Client(),
        _backendBaseUrlOverride = backendBaseUrl,
        _idTokenProvider = idTokenProvider;

  String get _backendBaseUrl =>
      (_backendBaseUrlOverride ?? ImageKitConfig.resolveBackendBaseUrl())
          .replaceAll(RegExp(r'/+$'), '');

  Uri _endpoint(String path) => Uri.parse('$_backendBaseUrl$path');

  Future<String> _requireAdminToken() async {
    if (_idTokenProvider != null) {
      final token = await _idTokenProvider();
      if (token != null && token.isNotEmpty) return token;
      throw const MediaOperationException(
        'Missing authentication token for media operation.',
      );
    }
    final user = (_auth ?? FirebaseAuth.instance).currentUser;
    if (user == null) {
      throw const MediaOperationException(
        'Admin authentication required before uploading or deleting media.',
      );
    }
    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw const MediaOperationException(
        'Failed to obtain Firebase ID token.',
      );
    }
    return token;
  }

  String _sanitizeFileName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    return cleaned.isEmpty ? 'file' : cleaned;
  }

  String _extensionOf(String fileName) {
    final idx = fileName.lastIndexOf('.');
    if (idx < 0 || idx == fileName.length - 1) return '';
    return fileName.substring(idx + 1).toLowerCase();
  }

  Future<BackendHealthStatus> checkBackendHealth() async {
    try {
      final res = await _httpClient
          .get(_endpoint('/api/health'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final ok = data['ok'] == true && data['imageKitConfigured'] == true;
        final endpoint =
            (data['urlEndpoint'] ?? ImageKitConfig.urlEndpoint).toString();
        return BackendHealthStatus(
          healthy: ok,
          message: ok
              ? 'Connected ($endpoint)'
              : 'Backend reachable, but IMAGEKIT_PRIVATE_KEY is missing.',
        );
      }
      return BackendHealthStatus(
        healthy: false,
        message: 'Backend returned HTTP ${res.statusCode}',
      );
    } catch (e) {
      return BackendHealthStatus(
        healthy: false,
        message:
            'Backend unreachable at ${_backendBaseUrl.isEmpty ? '/api/health' : _backendBaseUrl}: $e',
      );
    }
  }

  Future<StorageFileRef> uploadImage({
    required String folder,
    required String fileName,
    required Uint8List bytes,
    void Function(double progress)? onProgress,
  }) async {
    final ext = _extensionOf(fileName);
    final contentType = _allowedImageTypes[ext];
    if (contentType == null) {
      throw const StorageValidationException(
        'Invalid image type. Allowed formats: PNG, JPG, JPEG, WEBP, GIF.',
      );
    }
    if (bytes.isEmpty) {
      throw const StorageValidationException('Selected image file is empty.');
    }
    if (bytes.lengthInBytes > maxImageBytes) {
      throw const StorageValidationException(
        'Image size exceeds the 5 MB maximum limit.',
      );
    }

    return _uploadViaBackend(
      folder: folder,
      fileName: fileName,
      bytes: bytes,
      allowPdf: false,
      onProgress: onProgress,
    );
  }

  Future<StorageFileRef> uploadPdf({
    required String folder,
    required String fileName,
    required Uint8List bytes,
    void Function(double progress)? onProgress,
  }) async {
    final ext = _extensionOf(fileName);
    if (ext != 'pdf') {
      throw const StorageValidationException(
        'Invalid file type. Only PDF documents (.pdf) are allowed.',
      );
    }
    if (bytes.isEmpty) {
      throw const StorageValidationException('Selected PDF file is empty.');
    }
    if (bytes.lengthInBytes > maxPdfBytes) {
      throw const StorageValidationException(
        'PDF size exceeds the 10 MB maximum limit.',
      );
    }

    return _uploadViaBackend(
      folder: folder,
      fileName: fileName,
      bytes: bytes,
      allowPdf: true,
      onProgress: onProgress,
    );
  }

  Future<StorageFileRef> _uploadViaBackend({
    required String folder,
    required String fileName,
    required Uint8List bytes,
    required bool allowPdf,
    void Function(double progress)? onProgress,
  }) async {
    final token = await _requireAdminToken();
    final cleanFolder = folder.replaceAll(RegExp(r'^/+|/+$'), '');
    final sanitized = _sanitizeFileName(fileName);

    onProgress?.call(0.15);
    final payload = jsonEncode({
      'fileBase64': base64Encode(bytes),
      'fileName': sanitized,
      'folder': cleanFolder,
      'allowPdf': allowPdf,
    });

    onProgress?.call(0.45);
    final response = await _httpClient
        .post(
          _endpoint('/api/imagekit/upload'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: payload,
        )
        .timeout(const Duration(seconds: 45));

    final decoded = _tryDecodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final errMsg = decoded['error']?.toString() ??
          'Image upload failed (HTTP ${response.statusCode}).';
      throw MediaOperationException(errMsg);
    }

    final url = (decoded['imageUrl'] ?? decoded['url'] ?? '').toString();
    final fileId =
        (decoded['imageKitFileId'] ?? decoded['fileId'] ?? '').toString();
    final filePath =
        (decoded['imageKitFilePath'] ?? decoded['filePath'] ?? '').toString();

    if (url.isEmpty || fileId.isEmpty) {
      throw const MediaOperationException(
        'Invalid response from ImageKit backend: missing imageUrl or fileId.',
      );
    }

    onProgress?.call(1.0);
    return StorageFileRef(
      downloadUrl: url,
      storagePath: filePath,
      imageKitFileId: fileId,
      fileName: (decoded['fileName'] ?? sanitized).toString(),
      contentType: (decoded['contentType'] ?? '').toString(),
      fileSize: (decoded['fileSize'] is num)
          ? (decoded['fileSize'] as num).toInt()
          : bytes.lengthInBytes,
      uploadedAt: DateTime.now(),
    );
  }

  /// Deletes an asset from ImageKit using its [fileId].
  Future<void> deleteByFileId(String fileId) async {
    final cleanId = fileId.trim();
    if (cleanId.isEmpty) {
      throw const MediaOperationException(
        'Cannot delete image: missing ImageKit fileId.',
      );
    }
    final token = await _requireAdminToken();
    final response = await _httpClient
        .post(
          _endpoint('/api/imagekit/delete'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'fileId': cleanId}),
        )
        .timeout(const Duration(seconds: 25));

    final decoded = _tryDecodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final errMsg = decoded['error']?.toString() ??
          'ImageKit delete failed (HTTP ${response.statusCode}).';
      throw MediaOperationException(errMsg);
    }
  }

  /// Deletes either an ImageKit asset (preferred, via `imageKitFileId`) or a
  /// legacy Firebase Storage object (`storagePath` when `imageKitFileId` is empty).
  Future<void> deleteMedia(StorageFileRef ref) async {
    if (ref.imageKitFileId.isNotEmpty) {
      await deleteByFileId(ref.imageKitFileId);
      return;
    }
    if (ref.storagePath.isNotEmpty) {
      await deleteLegacyStoragePath(ref.storagePath);
    }
  }

  Future<void> deleteLegacyStoragePath(String storagePath) async {
    if (storagePath.trim().isEmpty) return;
    try {
      await (_storage ?? FirebaseStorage.instance)
          .ref()
          .child(storagePath)
          .delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') {
        rethrow;
      }
    }
  }

  /// Safe Replace Workflow:
  /// 1. Upload new file to ImageKit first.
  /// 2. Persist new ImageKit URL + fileId to Firestore via [persistToFirestore].
  ///    If Firestore save fails, cleans up the newly uploaded ImageKit file.
  /// 3. Delete the old file from ImageKit via old fileId if not referenced elsewhere.
  ///    If old deletion fails after Firestore update, records cleanup failure for retry.
  Future<ReplaceMediaResult> replaceMediaFlow({
    required StorageFileRef oldRef,
    required String folder,
    required String fileName,
    required Uint8List bytes,
    bool allowPdf = false,
    void Function(double progress)? onProgress,
    Future<void> Function(StorageFileRef newRef)? persistToFirestore,
    Future<bool> Function(String referenceKey)? isReferencedElsewhere,
  }) async {
    final newRef = allowPdf
        ? await uploadPdf(
            folder: folder,
            fileName: fileName,
            bytes: bytes,
            onProgress: onProgress,
          )
        : await uploadImage(
            folder: folder,
            fileName: fileName,
            bytes: bytes,
            onProgress: onProgress,
          );

    if (persistToFirestore != null) {
      try {
        await persistToFirestore(newRef);
      } catch (e) {
        // Roll back newly uploaded ImageKit asset to prevent orphaned files.
        try {
          await deleteMedia(newRef);
        } catch (cleanupErr) {
          await recordCleanupFailure(
            newRef,
            'Rollback after Firestore save error ($e): $cleanupErr',
          );
        }
        rethrow;
      }
    }

    String? warning;
    if (oldRef.isNotEmpty &&
        oldRef.referenceKey.isNotEmpty &&
        oldRef.referenceKey != newRef.referenceKey) {
      final stillUsed = isReferencedElsewhere != null &&
          await isReferencedElsewhere(oldRef.referenceKey);
      if (!stillUsed) {
        try {
          await deleteMedia(oldRef);
        } catch (e) {
          warning =
              'New image saved, but removing the previous ImageKit file failed: $e';
          await recordCleanupFailure(oldRef, e.toString());
        }
      }
    }

    return ReplaceMediaResult(newRef: newRef, oldCleanupWarning: warning);
  }

  /// Safe Delete Workflow:
  /// 1. Verify file is not referenced elsewhere.
  /// 2. Delete from ImageKit FIRST using its `fileId`.
  ///    If ImageKit deletion fails, throws without modifying Firestore.
  /// 3. Update Firestore via [persistRemovalToFirestore].
  Future<void> deleteMediaFlow({
    required StorageFileRef oldRef,
    Future<void> Function()? persistRemovalToFirestore,
    Future<bool> Function(String referenceKey)? isReferencedElsewhere,
  }) async {
    if (oldRef.isEmpty) {
      if (persistRemovalToFirestore != null) {
        await persistRemovalToFirestore();
      }
      return;
    }

    final refKey = oldRef.referenceKey;
    final stillUsed = refKey.isNotEmpty &&
        isReferencedElsewhere != null &&
        await isReferencedElsewhere(refKey);

    if (!stillUsed) {
      await deleteMedia(oldRef);
    }

    if (persistRemovalToFirestore != null) {
      await persistRemovalToFirestore();
    }
  }

  Future<void> recordCleanupFailure(StorageFileRef ref, String reason) async {
    if (ref.imageKitFileId.isEmpty && ref.storagePath.isEmpty) return;
    try {
      final db = _firestore ?? FirebaseFirestore.instance;
      await db.collection('failed_media_cleanups').add({
        'imageUrl': ref.downloadUrl,
        'imageKitFileId': ref.imageKitFileId,
        'imageKitFilePath': ref.storagePath,
        'reason': reason,
        'resolved': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  Map<String, dynamic> _tryDecodeJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return {};
  }
}
