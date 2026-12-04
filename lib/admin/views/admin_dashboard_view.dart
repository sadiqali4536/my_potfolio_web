import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/repositories/clients_repository.dart';
import 'package:code_way/core/repositories/inquiries_repository.dart';
import 'package:code_way/core/repositories/projects_repository.dart';
import 'package:code_way/core/repositories/services_repository.dart';
import 'package:code_way/core/repositories/skills_repository.dart';
import 'package:code_way/core/services/seed_service.dart';

class AdminDashboardView extends StatefulWidget {
  final ValueChanged<int> onNavigateIndex;

  const AdminDashboardView({super.key, required this.onNavigateIndex});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  final ProjectsRepository _projectsRepo = ProjectsRepository();
  final SkillsRepository _skillsRepo = SkillsRepository();
  final ServicesRepository _servicesRepo = ServicesRepository();
  final ClientsRepository _clientsRepo = ClientsRepository();
  final InquiriesRepository _inquiriesRepo = InquiriesRepository();
  final SeedService _seedService = SeedService();

  bool _loading = true;
  bool _seeding = false;
  String? _error;

  int _totalProjects = 0;
  int _publishedProjects = 0;
  int _hiddenProjects = 0;
  int _totalSkills = 0;
  int _totalServices = 0;
  int _totalClients = 0;
  int _totalInquiries = 0;
  int _unreadInquiries = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _projectsRepo.fetchAllAdmin(limit: 500),
        _skillsRepo.fetchAllAdmin(limit: 500),
        _servicesRepo.fetchAllAdmin(limit: 200),
        _clientsRepo.fetchAllAdmin(limit: 500),
        _inquiriesRepo.fetchAllInquiries(limit: 500),
      ]);

      final projects = results[0] as List;
      final skills = results[1] as List;
      final services = results[2] as List;
      final clients = results[3] as List;
      final inquiries = results[4] as List;

      if (!mounted) return;
      setState(() {
        _totalProjects = projects.length;
        _publishedProjects = projects.where((p) => p.isVisible == true).length;
        _hiddenProjects = projects.where((p) => p.isVisible != true).length;
        _totalSkills = skills.length;
        _totalServices = services.length;
        _totalClients = clients.length;
        _totalInquiries = inquiries.length;
        _unreadInquiries = inquiries.where((i) => i.isRead != true).length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load Firestore statistics: $e';
        _loading = false;
      });
    }
  }

  Future<void> _seedDefaults() async {
    setState(() => _seeding = true);
    try {
      final summary = await _seedService.seedMissingDefaults();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      await _loadStats();
      if (!mounted) return;
      if (summary.createdCount == 0) {
        showAdminSnackBar(
          context,
          'All default Firestore sections already exist. Nothing overwritten.',
        );
      } else {
        showAdminSnackBar(
          context,
          'Initialized ${summary.seededSections.join(', ')}.',
        );
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Seed failed: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminSectionHeader(
          title: 'Dashboard Overview',
          subtitle: 'Live Firebase Firestore metrics for your portfolio',
          action: Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _seeding ? null : _seedDefaults,
                icon: _seeding
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_upload_outlined, size: 18),
                label: const Text('Initialize Missing Defaults'),
              ),
              ElevatedButton.icon(
                onPressed: _loading ? null : _loadStats,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Refresh'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (_loading)
          const AdminLoadingState(message: 'Loading Firestore statistics...')
        else if (_error != null)
          AdminErrorState(message: _error!, onRetry: _loadStats)
        else ...[
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final cols = width < 560
                  ? 1
                  : (width < 900 ? 2 : (width < 1280 ? 3 : 4));
              final cardWidth = (width - (cols - 1) * 16) / cols;

              final stats = [
                _StatTileData(
                  'Total Projects',
                  '$_totalProjects',
                  Icons.work_outline,
                  AdminColors.primary,
                  () => widget.onNavigateIndex(3),
                ),
                _StatTileData(
                  'Published Projects',
                  '$_publishedProjects',
                  Icons.visibility_outlined,
                  AdminColors.success,
                  () => widget.onNavigateIndex(3),
                ),
                _StatTileData(
                  'Hidden Projects',
                  '$_hiddenProjects',
                  Icons.visibility_off_outlined,
                  AdminColors.warning,
                  () => widget.onNavigateIndex(3),
                ),
                _StatTileData(
                  'Total Skills',
                  '$_totalSkills',
                  Icons.bolt_outlined,
                  const Color(0xFF7C3AED),
                  () => widget.onNavigateIndex(4),
                ),
                _StatTileData(
                  'Total Services',
                  '$_totalServices',
                  Icons.design_services_outlined,
                  const Color(0xFF0891B2),
                  () => widget.onNavigateIndex(5),
                ),
                _StatTileData(
                  'Total Clients',
                  '$_totalClients',
                  Icons.business_outlined,
                  const Color(0xFF059669),
                  () => widget.onNavigateIndex(6),
                ),
                _StatTileData(
                  'Total Inquiries',
                  '$_totalInquiries',
                  Icons.inbox_outlined,
                  const Color(0xFF4F46E5),
                  () => widget.onNavigateIndex(10),
                ),
                _StatTileData(
                  'Unread Inquiries',
                  '$_unreadInquiries',
                  Icons.mark_email_unread_outlined,
                  _unreadInquiries > 0
                      ? AdminColors.danger
                      : AdminColors.textMuted,
                  () => widget.onNavigateIndex(10),
                ),
              ];

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: stats
                    .map(
                      (s) => SizedBox(
                        width: cardWidth,
                        child: InkWell(
                          onTap: s.onTap,
                          borderRadius: BorderRadius.circular(14),
                          child: AdminCard(
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: s.color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(s.icon, color: s.color),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.value,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: AdminColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        s.label,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AdminColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _StatTileData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _StatTileData(this.label, this.value, this.icon, this.color, this.onTap);
}
