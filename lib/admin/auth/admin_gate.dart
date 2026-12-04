import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:code_way/admin/admin_shell.dart';
import 'package:code_way/admin/auth/admin_login_page.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';
import 'package:code_way/admin/widgets/admin_form_fields.dart';
import 'package:code_way/core/services/auth_service.dart';

/// Protects the `/admin` route using Firebase Auth + `admin` custom claim
/// verified from the user's Firebase ID token.
class AdminGate extends StatefulWidget {
  const AdminGate({super.key});

  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  final AuthService _authService = AuthService();
  Future<bool>? _adminCheckFuture;
  String? _checkedUid;

  Future<bool> _verifyAdmin(User user) {
    if (_checkedUid == user.uid && _adminCheckFuture != null) {
      return _adminCheckFuture!;
    }
    _checkedUid = user.uid;
    _adminCheckFuture = _authService.isCurrentUserAdmin(forceRefresh: true);
    return _adminCheckFuture!;
  }

  void _recheck() {
    setState(() {
      _checkedUid = null;
      _adminCheckFuture = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AdminFormTheme.themeData,
      child: StreamBuilder<User?>(
        stream: _authService.authStateChanges,
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AdminColors.background,
            body: AdminLoadingState(message: 'Checking authentication...'),
          );
        }

        final user = authSnap.data;
        if (user == null) {
          _checkedUid = null;
          _adminCheckFuture = null;
          return AdminLoginPage(onLoginSuccess: _recheck);
        }

        return FutureBuilder<bool>(
          future: _verifyAdmin(user),
          builder: (context, claimSnap) {
            if (claimSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: AdminColors.background,
                body: AdminLoadingState(
                    message: 'Verifying administrator permissions...'),
              );
            }

            final isAdmin = claimSnap.data == true;
            if (!isAdmin) {
              final emailOrUid = user.email ?? user.uid;
              return Scaffold(
                backgroundColor: AdminColors.background,
                body: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: AdminCard(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lock_person_outlined,
                                size: 48, color: AdminColors.danger),
                            const SizedBox(height: 16),
                            const Text(
                              'Admin Custom Claim Required',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Signed in as $emailOrUid (UID: ${user.uid}), but this account does not have the Firebase `admin: true` custom claim yet.',
                              textAlign: TextAlign.center,
                              style:
                                  const TextStyle(color: AdminColors.textMuted),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AdminColors.background,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AdminColors.border),
                              ),
                              child: SelectableText(
                                '1. Save Service Account JSON as scripts/serviceAccountKey.json\n'
                                '2. Run in terminal:\n'
                                '   cd scripts && npm install && node set_admin_claim.js $emailOrUid\n'
                                '3. Click "Re-check Permissions" below.',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12.5,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 12,
                              runSpacing: 10,
                              alignment: WrapAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _recheck,
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: const Text('Re-check Permissions'),
                                ),
                                OutlinedButton(
                                  onPressed: () {
                                    Navigator.of(context)
                                        .pushReplacementNamed('/');
                                  },
                                  child: const Text('Public Site'),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    await _authService.signOut();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AdminColors.danger,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Sign Out'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            return AdminShell(user: user);
          },
        );
      },
    ),
    );
  }
}
