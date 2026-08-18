import 'package:firebase_auth/firebase_auth.dart';

/// Repository for managing authentication with Firebase Auth.
/// Handles sign in, sign up, sign out, and exposes the auth state stream.
class AuthRepository {
  final FirebaseAuth _auth;

  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  /// Stream of authentication state changes.
  /// Emits the current [User] when signed in, or null when signed out.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Current signed-in user, or null if not authenticated.
  User? get currentUser => _auth.currentUser;

  /// Sign in with email and password.
  /// Throws [AuthException] on failure (wrong password, user not found, etc.).
  Future<User> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user == null) {
        throw AuthException('Sign in failed. Please try again.');
      }
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    }
  }

  /// Create a new account with email and password.
  /// Throws [AuthException] on failure (email in use, weak password, etc.).
  Future<User> signUpWithEmail(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user == null) {
        throw AuthException('Account creation failed. Please try again.');
      }
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    }
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Map Firebase auth error codes to friendly messages.
  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}

/// Custom exception for authentication errors with friendly messages.
class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => message;
}
