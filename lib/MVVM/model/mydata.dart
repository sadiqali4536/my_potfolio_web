import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/utils/validators.dart';

/// Compatibility bridge kept for existing references.
/// All portfolio data now flows through [PortfolioController] and Firebase.
class Mydata {
  static String get phoneNumber =>
      PortfolioController.instance.profile.phoneNumber;
  static String get emailAddress =>
      PortfolioController.instance.profile.emailAddress;
  static String get experienceYears =>
      PortfolioController.instance.profile.experienceYears;
  static String get resumeLink =>
      PortfolioController.instance.profile.effectiveResumeUrl;
  static String get profileImage =>
      PortfolioController.instance.profile.fallbackProfileAsset;

  static List<Map<String, dynamic>> get projects => PortfolioController
      .instance.projects
      .map((p) => p.toLegacyMap())
      .toList();

  static String get whatsappLink => PortfolioController.instance.whatsappUrl;

  static Future<void> fetchData({bool forceRefresh = false}) async {
    await PortfolioController.instance.loadPublicPortfolio(
      forceRefresh: forceRefresh,
    );
  }

  /// Launches a validated external URL (`https`, `http`, `mailto`, `tel`).
  static Future<void> launchUrlLink(String url) async {
    final trimmed = url.trim();
    if (!AppValidators.isValidLaunchUrl(trimmed)) {
      debugPrint('Blocked or invalid URL: $url');
      return;
    }
    final uri = Uri.parse(trimmed);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch $trimmed');
    }
  }
}
