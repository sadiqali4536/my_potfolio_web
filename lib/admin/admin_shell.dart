import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:code_way/admin/views/about_admin_view.dart';
import 'package:code_way/admin/views/admin_dashboard_view.dart';
import 'package:code_way/admin/views/admin_settings_view.dart';
import 'package:code_way/admin/views/clients_admin_view.dart';
import 'package:code_way/admin/views/footer_settings_admin_view.dart';
import 'package:code_way/admin/views/highlights_admin_view.dart';
import 'package:code_way/admin/views/inquiries_admin_view.dart';
import 'package:code_way/admin/views/profile_hero_admin_view.dart';
import 'package:code_way/admin/views/projects_admin_view.dart';
import 'package:code_way/admin/views/services_admin_view.dart';
import 'package:code_way/admin/views/skills_admin_view.dart';
import 'package:code_way/admin/views/social_links_admin_view.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/core/repositories/inquiries_repository.dart';
import 'package:code_way/core/services/auth_service.dart';

class _AdminNavItem {
  final int index;
  final String label;
  final IconData icon;
  final bool isLogout;

  const _AdminNavItem({
    required this.index,
    required this.label,
    required this.icon,
    this.isLogout = false,
  });
}

class AdminShell extends StatefulWidget {
  final User user;

  const AdminShell({super.key, required this.user});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final AuthService _authService = AuthService();
  final InquiriesRepository _inquiriesRepo = InquiriesRepository();

  int _selectedIndex = 0;
  int _unreadInquiries = 0;

  static const List<_AdminNavItem> _navItems = [
    _AdminNavItem(index: 0, label: 'Dashboard', icon: Icons.dashboard_outlined),
    _AdminNavItem(
        index: 1, label: 'Profile & Hero', icon: Icons.person_outline),
    _AdminNavItem(index: 2, label: 'About', icon: Icons.badge_outlined),
    _AdminNavItem(index: 3, label: 'Projects / Works', icon: Icons.work_outline),
    _AdminNavItem(index: 4, label: 'Skills', icon: Icons.bolt_outlined),
    _AdminNavItem(
        index: 5, label: 'Services', icon: Icons.design_services_outlined),
    _AdminNavItem(index: 6, label: 'Clients', icon: Icons.groups_outlined),
    _AdminNavItem(
      index: 7,
      label: 'Experience Highlights',
      icon: Icons.workspace_premium_outlined,
    ),
    _AdminNavItem(index: 8, label: 'Social Links', icon: Icons.share_outlined),
    _AdminNavItem(
        index: 9, label: 'Footer Settings', icon: Icons.web_asset_outlined),
    _AdminNavItem(
        index: 10, label: 'Contact Inquiries', icon: Icons.inbox_outlined),
    _AdminNavItem(index: 11, label: 'Settings', icon: Icons.settings_outlined),
    _AdminNavItem(
      index: 12,
      label: 'Logout',
      icon: Icons.logout,
      isLogout: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _refreshUnreadCount();
  }

  Future<void> _refreshUnreadCount() async {
    try {
      final inquiries = await _inquiriesRepo.fetchAllInquiries(limit: 200);
      if (!mounted) return;
      setState(() {
        _unreadInquiries = inquiries.where((e) => !e.isRead).length;
      });
    } catch (_) {}
  }

  Future<void> _handleLogout() async {
    final confirm = await showAdminConfirmDialog(
      context,
      title: 'Sign Out',
      message: 'Sign out of the Admin Panel?',
      confirmLabel: 'Logout',
    );
    if (!confirm) return;
    await _authService.signOut();
  }

  void _selectIndex(int index, {bool closeDrawer = false}) {
    if (closeDrawer && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    if (index == 12) {
      _handleLogout();
      return;
    }
    setState(() => _selectedIndex = index);
    if (index == 0 || index == 10) {
      _refreshUnreadCount();
    }
  }

  Widget _buildActiveView() {
    switch (_selectedIndex) {
      case 0:
        return AdminDashboardView(
          onNavigateIndex: (idx) => _selectIndex(idx),
        );
      case 1:
        return const ProfileHeroAdminView();
      case 2:
        return const AboutAdminView();
      case 3:
        return const ProjectsAdminView();
      case 4:
        return const SkillsAdminView();
      case 5:
        return const ServicesAdminView();
      case 6:
        return const ClientsAdminView();
      case 7:
        return const HighlightsAdminView();
      case 8:
        return const SocialLinksAdminView();
      case 9:
        return const FooterSettingsAdminView();
      case 10:
        return InquiriesAdminView(
          onInquiriesChanged: _refreshUnreadCount,
        );
      case 11:
        return AdminSettingsView(
          user: widget.user,
          onSignedOut: _handleLogout,
        );
      default:
        return AdminDashboardView(
          onNavigateIndex: (idx) => _selectIndex(idx),
        );
    }
  }

  String get _currentSectionLabel {
    final item = _navItems.firstWhere(
      (e) => e.index == _selectedIndex,
      orElse: () => _navItems.first,
    );
    return item.label;
  }

  Widget _buildSidebar({required bool isDrawer}) {
    return Container(
      width: 264,
      color: AdminColors.sidebarBg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AdminColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sadiqali N.M',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Portfolio Admin',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              itemCount: _navItems.length,
              itemBuilder: (context, idx) {
                final item = _navItems[idx];
                final selected = _selectedIndex == item.index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    color: selected
                        ? AdminColors.sidebarActive
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _selectIndex(
                        item.index,
                        closeDrawer: isDrawer,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              size: 20,
                              color: item.isLogout
                                  ? const Color(0xFFF87171)
                                  : (selected
                                      ? Colors.white
                                      : Colors.white70),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: item.isLogout
                                      ? const Color(0xFFF87171)
                                      : (selected
                                          ? Colors.white
                                          : Colors.white70),
                                ),
                              ),
                            ),
                            if (item.index == 10 && _unreadInquiries > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AdminColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$_unreadInquiries',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar({required bool isDesktop}) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AdminColors.surface,
        border: Border(bottom: BorderSide(color: AdminColors.border)),
      ),
      child: Row(
        children: [
          if (!isDesktop)
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
          Expanded(
            child: Row(
              children: [
                const Text(
                  'Admin',
                  style: TextStyle(color: AdminColors.textMuted, fontSize: 14),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: AdminColors.textMuted,
                  ),
                ),
                Flexible(
                  child: Text(
                    _currentSectionLabel,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AdminColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isDesktop && widget.user.email != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AdminColors.background,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AdminColors.border),
              ),
              child: Text(
                widget.user.email!,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AdminColors.textMuted,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pushNamed('/'),
            icon: const Icon(Icons.open_in_new, size: 16),
            label: const Text('View Live Site'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 960;

    return Theme(
      data: AdminFormTheme.themeData,
      child: Scaffold(
        drawer: isDesktop ? null : Drawer(child: _buildSidebar(isDrawer: true)),
        body: Row(
          children: [
            if (isDesktop) _buildSidebar(isDrawer: false),
            Expanded(
              child: Column(
                children: [
                  _buildTopBar(isDesktop: isDesktop),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(isDesktop ? 28 : 16),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: _buildActiveView(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
