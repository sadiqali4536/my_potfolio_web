import 'package:cloud_firestore/cloud_firestore.dart';

/// Metadata reference for a file hosted in ImageKit (or legacy Firebase Storage).
/// Firestore stores only this URL + fileId metadata — never binary or Base64 bytes.
class StorageFileRef {
  final String downloadUrl;
  final String storagePath;
  final String imageKitFileId;
  final String fileName;
  final String contentType;
  final int fileSize;
  final DateTime? uploadedAt;

  const StorageFileRef({
    this.downloadUrl = '',
    this.storagePath = '',
    this.imageKitFileId = '',
    this.fileName = '',
    this.contentType = '',
    this.fileSize = 0,
    this.uploadedAt,
  });

  String get imageUrl => downloadUrl;
  String get imageKitFilePath => storagePath;
  String get effectiveFileId => imageKitFileId;
  bool get isImageKit => imageKitFileId.isNotEmpty;

  bool get isEmpty =>
      downloadUrl.isEmpty && storagePath.isEmpty && imageKitFileId.isEmpty;
  bool get isNotEmpty => !isEmpty;

  /// Canonical key used to check duplicate references across Firestore docs.
  String get referenceKey =>
      imageKitFileId.isNotEmpty ? imageKitFileId : storagePath;

  factory StorageFileRef.fromMap(dynamic raw) {
    if (raw == null) return const StorageFileRef();
    if (raw is String) {
      return StorageFileRef(downloadUrl: raw);
    }
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      return StorageFileRef(
        downloadUrl: (map['imageUrl'] ?? map['downloadUrl'] ?? '').toString(),
        storagePath:
            (map['imageKitFilePath'] ?? map['storagePath'] ?? '').toString(),
        imageKitFileId: (map['imageKitFileId'] ?? map['fileId'] ?? '').toString(),
        fileName: (map['fileName'] ?? '').toString(),
        contentType: (map['contentType'] ?? '').toString(),
        fileSize: (map['fileSize'] is num) ? (map['fileSize'] as num).toInt() : 0,
        uploadedAt: _parseDate(map['uploadedAt'] ?? map['updatedAt']),
      );
    }
    return const StorageFileRef();
  }

  Map<String, dynamic> toMap({bool includeServerTimestamp = false}) {
    return {
      'imageUrl': downloadUrl,
      'imageKitFileId': imageKitFileId,
      'imageKitFilePath': storagePath,
      'downloadUrl': downloadUrl,
      'storagePath': storagePath,
      'fileName': fileName,
      'contentType': contentType,
      'fileSize': fileSize,
      if (uploadedAt != null) 'uploadedAt': Timestamp.fromDate(uploadedAt!),
      if (includeServerTimestamp) 'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  StorageFileRef copyWith({
    String? downloadUrl,
    String? storagePath,
    String? imageKitFileId,
    String? fileName,
    String? contentType,
    int? fileSize,
    DateTime? uploadedAt,
  }) {
    return StorageFileRef(
      downloadUrl: downloadUrl ?? this.downloadUrl,
      storagePath: storagePath ?? this.storagePath,
      imageKitFileId: imageKitFileId ?? this.imageKitFileId,
      fileName: fileName ?? this.fileName,
      contentType: contentType ?? this.contentType,
      fileSize: fileSize ?? this.fileSize,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  return null;
}
