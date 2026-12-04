import 'package:flutter/foundation.dart';
import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/models/client_model.dart';
import 'package:code_way/core/models/highlight_model.dart';
import 'package:code_way/core/models/portfolio_profile_model.dart';
import 'package:code_way/core/models/project_model.dart';
import 'package:code_way/core/models/service_model.dart';
import 'package:code_way/core/models/site_settings_model.dart';
import 'package:code_way/core/models/skill_model.dart';
import 'package:code_way/core/models/social_link_model.dart';
import 'package:code_way/core/repositories/clients_repository.dart';
import 'package:code_way/core/repositories/highlights_repository.dart';
import 'package:code_way/core/repositories/portfolio_repository.dart';
import 'package:code_way/core/repositories/projects_repository.dart';
import 'package:code_way/core/repositories/services_repository.dart';
import 'package:code_way/core/repositories/settings_repository.dart';
import 'package:code_way/core/repositories/skills_repository.dart';
import 'package:code_way/core/repositories/social_links_repository.dart';

/// Single centralized public portfolio state controller backed by Firestore
/// with verified static fallback defaults.
class PortfolioController extends ChangeNotifier {
  PortfolioController._internal();
  static final PortfolioController instance = PortfolioController._internal();

  final PortfolioRepository _portfolioRepo = PortfolioRepository();
  final ProjectsRepository _projectsRepo = ProjectsRepository();
  final SkillsRepository _skillsRepo = SkillsRepository();
  final ServicesRepository _servicesRepo = ServicesRepository();
  final ClientsRepository _clientsRepo = ClientsRepository();
  final HighlightsRepository _highlightsRepo = HighlightsRepository();
  final SocialLinksRepository _socialLinksRepo = SocialLinksRepository();
  final SettingsRepository _settingsRepo = SettingsRepository();

  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  PortfolioProfileModel _profile = DefaultPortfolioData.profile;
  SiteSettingsModel _settings = DefaultPortfolioData.settings;
  List<ProjectModel> _projects = const [];
  List<SkillModel> _skills = DefaultPortfolioData.skills;
  List<ServiceModel> _services = DefaultPortfolioData.services;
  List<ClientModel> _clients = DefaultPortfolioData.clients;
  List<HighlightModel> _highlights = DefaultPortfolioData.highlights;
  List<SocialLinkModel> _socialLinks = DefaultPortfolioData.socialLinks;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  PortfolioProfileModel get profile => _profile;
  SiteSettingsModel get settings => _settings;
  List<ProjectModel> get projects => _projects;
  List<SkillModel> get skills => _skills;
  List<ServiceModel> get services => _services;
  List<ClientModel> get clients => _clients;
  List<HighlightModel> get highlights => _highlights;
  List<SocialLinkModel> get socialLinks => _socialLinks;

  String get whatsappUrl {
    for (final link in _socialLinks) {
      if (link.platform.toLowerCase() == 'whatsapp' && link.url.isNotEmpty) {
        return link.url;
      }
    }
    return '';
  }

  Future<void> loadPublicPortfolio({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _safeFetch(() => _portfolioRepo.fetchPublicProfile()),
        _safeFetch(() => _projectsRepo.fetchPublic()),
        _safeFetch(() => _skillsRepo.fetchPublic()),
        _safeFetch(() => _servicesRepo.fetchPublic()),
        _safeFetch(() => _clientsRepo.fetchPublic()),
        _safeFetch(() => _highlightsRepo.fetchPublic()),
        _safeFetch(() => _socialLinksRepo.fetchPublic()),
        _safeFetch(() => _settingsRepo.fetchPublicSettings()),
      ]);

      final fetchedProfile = results[0] as PortfolioProfileModel?;
      final fetchedProjects = results[1] as List<ProjectModel>?;
      final fetchedSkills = results[2] as List<SkillModel>?;
      final fetchedServices = results[3] as List<ServiceModel>?;
      final fetchedClients = results[4] as List<ClientModel>?;
      final fetchedHighlights = results[5] as List<HighlightModel>?;
      final fetchedSocialLinks = results[6] as List<SocialLinkModel>?;
      final fetchedSettings = results[7] as SiteSettingsModel?;

      if (fetchedProfile != null) {
        _profile = fetchedProfile;
      }
      if (fetchedProjects != null) {
        _projects = fetchedProjects;
      }
      if (fetchedSkills != null && fetchedSkills.isNotEmpty) {
        _skills = fetchedSkills;
      }
      if (fetchedServices != null && fetchedServices.isNotEmpty) {
        _services = fetchedServices;
      }
      if (fetchedClients != null && fetchedClients.isNotEmpty) {
        _clients = fetchedClients;
      }
      if (fetchedHighlights != null && fetchedHighlights.isNotEmpty) {
        _highlights = fetchedHighlights;
      }
      if (fetchedSocialLinks != null && fetchedSocialLinks.isNotEmpty) {
        _socialLinks = fetchedSocialLinks;
      }
      if (fetchedSettings != null) {
        _settings = fetchedSettings;
      }

      _hasLoaded = true;
    } catch (e) {
      _errorMessage = 'Unable to refresh portfolio data. Showing saved defaults.';
      debugPrint('PortfolioController loadPublicPortfolio error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<T?> _safeFetch<T>(Future<T> Function() loader) async {
    try {
      return await loader();
    } catch (e) {
      debugPrint('Firestore section load fallback: $e');
      return null;
    }
  }
}
