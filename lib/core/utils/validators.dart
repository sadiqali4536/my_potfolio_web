class AppValidators {
  static final RegExp _emailRegex =
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static bool isValidEmail(String value) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty &&
        trimmed.length <= 180 &&
        _emailRegex.hasMatch(trimmed);
  }

  static bool isValidLaunchUrl(String value, {bool allowMailTel = true}) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return false;
    final scheme = uri.scheme.toLowerCase();
    if (scheme == 'https' || scheme == 'http') {
      return uri.host.isNotEmpty;
    }
    if (allowMailTel && (scheme == 'mailto' || scheme == 'tel')) {
      return uri.path.isNotEmpty;
    }
    return false;
  }

  static String? validateOptionalUrl(String? value, {bool allowMailTel = true}) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return null;
    if (!isValidLaunchUrl(trimmed, allowMailTel: allowMailTel)) {
      return 'Enter a valid URL (e.g., https://...)';
    }
    return null;
  }

  static String? validateRequiredUrl(String? value, {bool allowMailTel = true}) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'URL is required';
    if (!isValidLaunchUrl(trimmed, allowMailTel: allowMailTel)) {
      return 'Enter a valid URL (e.g., https://...)';
    }
    return null;
  }

  static String? validateRequired(String? value, String label) {
    if ((value ?? '').trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }
}
