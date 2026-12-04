import 'package:firebase_auth/firebase_auth.dart';

class AdminUnauthorizedException implements Exception {
  final String message;
  const AdminUnauthorizedException([
    this.message = 'This account does not have administrator privileges.',
  ]);

  @override
  String toString() => message;
}

class AuthService {
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Verifies the `admin == true` custom claim from the user's Firebase ID token.
  /// Never trusts client-side flags or Firestore booleans.
  Future<bool> isCurrentUserAdmin({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      final tokenResult = await user.getIdTokenResult(forceRefresh);
      final claims = tokenResult.claims;
      return claims != null && claims['admin'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Authentication failed.',
      );
    }
    return user;
  }

  Future<User> signInAdmin({
    required String email,
    required String password,
  }) async {
    final user = await signInWithEmail(email: email, password: password);

    // Force-refresh ID token to read server-assigned custom claims.
    final tokenResult = await user.getIdTokenResult(true);
    final isAdmin = tokenResult.claims?['admin'] == true;
    if (!isAdmin) {
      await _auth.signOut();
      throw const AdminUnauthorizedException(
        'Access denied: administrator custom claim is not assigned to this account.',
      );
    }
    return user;
  }

  Future<void> changePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AdminUnauthorizedException('Not signed in.');
    }
    await user.updatePassword(newPassword);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
