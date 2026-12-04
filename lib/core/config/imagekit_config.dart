import 'package:flutter/foundation.dart';

/// Public, non-secret ImageKit & backend endpoint configuration.
///
/// The ImageKit Private Key is NEVER stored in the Flutter app — all
/// authenticated uploads and deletions go through the secure backend.
class ImageKitConfig {
  static const String urlEndpoint = 'https://ik.imagekit.io/ymugeqxzm';
  static const String imageKitId = 'ymugeqxzm';
  static const String publicKey = 'public_rE/4Xc7t6TCTh/B+WUghQDyx/qs=';

  static const String _envBackendUrl = String.fromEnvironment(
    'IMAGEKIT_BACKEND_URL',
    defaultValue: '',
  );

  /// Resolves the backend base URL:
  /// 1. `--dart-define=IMAGEKIT_BACKEND_URL=https://...` if provided.
  /// 2. Local Node backend (`http://localhost:8787`) when running on localhost.
  /// 3. Empty string (same-origin `/api/imagekit/...` serverless routes) on
  ///    production web hosts.
  static String resolveBackendBaseUrl() {
    final override = _envBackendUrl.trim();
    if (override.isNotEmpty) {
      return override.replaceAll(RegExp(r'/+$'), '');
    }
    if (kIsWeb) {
      final host = Uri.base.host.toLowerCase();
      if (host == 'localhost' || host == '127.0.0.1') {
        return 'http://localhost:8787';
      }
      return '';
    }
    return 'http://localhost:8787';
  }
}
