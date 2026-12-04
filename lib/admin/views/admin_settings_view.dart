import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/core/controllers/portfolio_controller.dart';
import 'package:code_way/core/services/auth_service.dart';
import 'package:code_way/core/services/seed_service.dart';
import 'package:code_way/core/services/storage_service.dart';

class AdminSettingsView extends StatefulWidget {
  final User user;
  final VoidCallback onSignedOut;

  const AdminSettingsView({
    super.key,
    required this.user,
    required this.onSignedOut,
  });

  @override
  State<AdminSettingsView> createState() => _AdminSettingsViewState();
}

class _AdminSettingsViewState extends State<AdminSettingsView> {
  final AuthService _authService = AuthService();
  final SeedService _seedService = SeedService();
  final StorageService _storageService = StorageService();

  final _passwordFormKey = GlobalKey<FormState>();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _obscurePasswords = true;
  bool? _claimVerified;
  bool _checkingDiagnostics = false;
  bool _updatingPassword = false;
  bool _seeding = false;
  bool _refreshingCache = false;
  String? _firestoreStatus;
  String? _storageStatus;

  @override
  void initState() {
    super.initState();
    _runDiagnostics();
  }

  @override
  void dispose() {
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _runDiagnostics() async {
    setState(() {
      _checkingDiagnostics = true;
      _claimVerified = null;
      _firestoreStatus = 'Checking...';
      _storageStatus = 'Checking...';
    });

    await Future.wait([
      () async {
        bool claimOk = false;
        try {
          claimOk = await _authService
              .isCurrentUserAdmin(forceRefresh: true)
              .timeout(const Duration(seconds: 8));
        } catch (_) {
          claimOk = false;
        }
        if (mounted) setState(() => _claimVerified = claimOk);
      }(),
      () async {
        String firestoreMsg;
        try {
          await FirebaseFirestore.instance
              .collection('portfolio')
              .doc('main')
              .get()
              .timeout(const Duration(seconds: 8));
          firestoreMsg = 'Connected (Firestore read succeeded)';
        } catch (e) {
          firestoreMsg = 'Error: $e';
        }
        if (mounted) setState(() => _firestoreStatus = firestoreMsg);
      }(),
      () async {
        final health = await _storageService.checkBackendHealth();
        if (mounted) {
          setState(() => _storageStatus = health.message);
        }
      }(),
    ]);

    if (mounted) {
      setState(() => _checkingDiagnostics = false);
    }
  }

  Future<void> _changePassword() async {
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;
    setState(() => _updatingPassword = true);
    try {
      await _authService.changePassword(_newPasswordCtrl.text);
      _newPasswordCtrl.clear();
      _confirmPasswordCtrl.clear();
      if (mounted) {
        showAdminSnackBar(context, 'Password updated successfully.');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        showAdminSnackBar(
          context,
          e.code == 'requires-recent-login'
              ? 'For security, please log out and sign in again before changing your password.'
              : (e.message ?? 'Failed to update password.'),
          isError: true,
        );
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Error: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _updatingPassword = false);
    }
  }

  Future<void> _seedDefaults() async {
    setState(() => _seeding = true);
    try {
      final summary = await _seedService.seedMissingDefaults();
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (!mounted) return;
      if (summary.createdCount == 0) {
        showAdminSnackBar(
          context,
          'All default Firestore sections already exist. Nothing overwritten.',
        );
      } else {
        showAdminSnackBar(
          context,
          'Seeded ${summary.createdCount} record(s): ${summary.seededSections.join(", ")}.',
        );
      }
    } catch (e) {
      if (mounted) showAdminSnackBar(context, 'Seed failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  Future<void> _refreshPublicData() async {
    setState(() => _refreshingCache = true);
    try {
      await PortfolioController.instance.loadPublicPortfolio(forceRefresh: true);
      if (mounted) {
        showAdminSnackBar(context, 'Public portfolio cache refreshed.');
      }
    } catch (e) {
      if (mounted) {
        showAdminSnackBar(context, 'Refresh failed: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _refreshingCache = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AdminSectionHeader(
          title: 'Admin Settings',
          subtitle:
              'Account security, custom claim verification, Firebase connectivity diagnostics, and database seeding.',
        ),
        const SizedBox(height: 20),
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Administrator Account & Firebase Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _checkingDiagnostics ? null : _runDiagnostics,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(
                      _checkingDiagnostics ? 'Checking...' : 'Re-check',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _InfoRow(label: 'Email', value: widget.user.email ?? 'Unknown'),
              _InfoRow(label: 'UID', value: widget.user.uid),
              _InfoRow(
                label: 'Admin Custom Claim',
                value: _claimVerified == null
                    ? 'Checking...'
                    : (_claimVerified!
                        ? 'Verified (admin == true)'
                        : 'Not verified'),
                valueColor: _claimVerified == null
                    ? AdminColors.warning
                    : (_claimVerified!
                        ? AdminColors.success
                        : AdminColors.danger),
              ),
              _InfoRow(
                label: 'Cloud Firestore',
                value: _firestoreStatus ?? 'Checking...',
                valueColor: (_firestoreStatus ?? '').startsWith('Connected')
                    ? AdminColors.success
                    : AdminColors.warning,
              ),
              _InfoRow(
                label: 'ImageKit Media Backend',
                value: _storageStatus ?? 'Checking...',
                valueColor: (_storageStatus ?? '').startsWith('Connected')
                    ? AdminColors.success
                    : AdminColors.warning,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AdminCard(
          child: Form(
            key: _passwordFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AdminFormSectionHeader(
                  icon: Icons.lock_reset_outlined,
                  title: 'Change Password',
                  subtitle:
                      'Use at least 8 characters for your administrator login.',
                ),
                AdminResponsiveRow(
                  first: AdminTextFormField(
                    controller: _newPasswordCtrl,
                    label: 'New Password',
                    hintText: 'Minimum 8 characters',
                    prefixIcon: Icons.lock_outline,
                    isRequired: true,
                    obscureText: _obscurePasswords,
                    suffixIcon: IconButton(
                      tooltip: _obscurePasswords
                          ? 'Show passwords'
                          : 'Hide passwords',
                      onPressed: () => setState(
                          () => _obscurePasswords = !_obscurePasswords),
                      icon: Icon(
                        _obscurePasswords
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.length < 8) {
                        return 'Password must be at least 8 characters';
                      }
                      return null;
                    },
                  ),
                  second: AdminTextFormField(
                    controller: _confirmPasswordCtrl,
                    label: 'Confirm New Password',
                    hintText: 'Re-enter new password',
                    prefixIcon: Icons.verified_user_outlined,
                    isRequired: true,
                    obscureText: _obscurePasswords,
                    validator: (v) {
                      if (v != _newPasswordCtrl.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _updatingPassword ? null : _changePassword,
                  icon: const Icon(Icons.lock_reset),
                  label: Text(
                    _updatingPassword ? 'Updating...' : 'Update Password',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Maintenance Actions',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: _refreshingCache ? null : _refreshPublicData,
                    icon: const Icon(Icons.sync),
                    label: Text(
                      _refreshingCache
                          ? 'Refreshing...'
                          : 'Refresh Portfolio Data',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _seeding ? null : _seedDefaults,
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: Text(
                      _seeding
                          ? 'Seeding...'
                          : 'Seed Missing Default Data',
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.danger,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: widget.onSignedOut,
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(
              label,
              style: const TextStyle(
                color: AdminColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: TextStyle(
                color: valueColor ?? AdminColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
