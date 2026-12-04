import 'package:code_way/core/data/default_portfolio_data.dart';
import 'package:code_way/core/repositories/clients_repository.dart';
import 'package:code_way/core/repositories/highlights_repository.dart';
import 'package:code_way/core/repositories/portfolio_repository.dart';
import 'package:code_way/core/repositories/services_repository.dart';
import 'package:code_way/core/repositories/settings_repository.dart';
import 'package:code_way/core/repositories/skills_repository.dart';
import 'package:code_way/core/repositories/social_links_repository.dart';

class SeedSummary {
  final int createdCount;
  final List<String> seededSections;

  const SeedSummary({
    required this.createdCount,
    required this.seededSections,
  });
}

/// Controlled one-time database initializer for authenticated admins.
/// Never overwrites existing Firestore records and never runs automatically
/// for unauthenticated public visitors.
class SeedService {
  final PortfolioRepository _portfolioRepo;
  final SettingsRepository _settingsRepo;
  final SkillsRepository _skillsRepo;
  final ServicesRepository _servicesRepo;
  final ClientsRepository _clientsRepo;
  final HighlightsRepository _highlightsRepo;
  final SocialLinksRepository _socialLinksRepo;

  SeedService({
    PortfolioRepository? portfolioRepo,
    SettingsRepository? settingsRepo,
    SkillsRepository? skillsRepo,
    ServicesRepository? servicesRepo,
    ClientsRepository? clientsRepo,
    HighlightsRepository? highlightsRepo,
    SocialLinksRepository? socialLinksRepo,
  })  : _portfolioRepo = portfolioRepo ?? PortfolioRepository(),
        _settingsRepo = settingsRepo ?? SettingsRepository(),
        _skillsRepo = skillsRepo ?? SkillsRepository(),
        _servicesRepo = servicesRepo ?? ServicesRepository(),
        _clientsRepo = clientsRepo ?? ClientsRepository(),
        _highlightsRepo = highlightsRepo ?? HighlightsRepository(),
        _socialLinksRepo = socialLinksRepo ?? SocialLinksRepository();

  Future<SeedSummary> seedMissingDefaults() async {
    int created = 0;
    final seeded = <String>[];

    if (!await _portfolioRepo.exists()) {
      await _portfolioRepo.saveProfile(DefaultPortfolioData.profile);
      created++;
      seeded.add('Profile & About');
    }

    if (!await _settingsRepo.exists()) {
      await _settingsRepo.saveSettings(DefaultPortfolioData.settings);
      created++;
      seeded.add('Footer Settings');
    }

    if (!await _skillsRepo.hasAnyDocuments()) {
      for (final skill in DefaultPortfolioData.skills) {
        await _skillsRepo.set(skill.id, skill.toMap(isNew: true), merge: false);
        created++;
      }
      seeded.add('Skills (${DefaultPortfolioData.skills.length})');
    }

    if (!await _servicesRepo.hasAnyDocuments()) {
      for (final service in DefaultPortfolioData.services) {
        await _servicesRepo.set(service.id, service.toMap(isNew: true),
            merge: false);
        created++;
      }
      seeded.add('Services (${DefaultPortfolioData.services.length})');
    }

    if (!await _clientsRepo.hasAnyDocuments()) {
      for (final client in DefaultPortfolioData.clients) {
        await _clientsRepo.set(client.id, client.toMap(isNew: true),
            merge: false);
        created++;
      }
      seeded.add('Clients (${DefaultPortfolioData.clients.length})');
    }

    if (!await _highlightsRepo.hasAnyDocuments()) {
      for (final highlight in DefaultPortfolioData.highlights) {
        await _highlightsRepo.set(highlight.id, highlight.toMap(isNew: true),
            merge: false);
        created++;
      }
      seeded.add('Highlights (${DefaultPortfolioData.highlights.length})');
    }

    if (!await _socialLinksRepo.hasAnyDocuments()) {
      for (final link in DefaultPortfolioData.socialLinks) {
        await _socialLinksRepo.set(link.id, link.toMap(isNew: true),
            merge: false);
        created++;
      }
      seeded.add('Social Links (${DefaultPortfolioData.socialLinks.length})');
    }

    return SeedSummary(createdCount: created, seededSections: seeded);
  }
}
