import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../services/auth/auth_user.dart';
import '../../services/auth/firebase_auth_user.dart';

/// Abstract interface for authentication providers
/// 
/// This allows the BLoC to work with different authentication backends
abstract class AuthProvider {
  /// Get the current authenticated user
  AuthUser? get currentUser;

  /// Check if current user's email is verified
  bool get isEmailVerified;

  /// Get a stream of authentication state changes
  Stream<AuthUser?> get authStateChanges;

  /// Initialize authentication (check current state)
  Future<void> initialize();

  /// Login with email and password
  Future<void> login({
    required String email,
    required String password,
  });

  /// Logout the current user
  Future<void> logout();

  /// Register a new user with email and password
  Future<void> register({
    required String email,
    required String password,
  });

  /// Send email verification
  Future<void> sendEmailVerification();

  /// Reload the current user
  Future<void> reload();

  /// Send password reset email
  Future<void> sendPasswordResetEmail({required String email});
}

/// Firebase implementation of AuthProvider
class FirebaseAuthProvider implements AuthProvider {
  final firebase_auth.FirebaseAuth _firebaseAuth;

  FirebaseAuthProvider({firebase_auth.FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance;

  @override
  AuthUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    return user != null ? FirebaseAuthUser(user) : null;
  }

  @override
  bool get isEmailVerified {
    return _firebaseAuth.currentUser?.emailVerified ?? false;
  }

  @override
  Stream<AuthUser?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map((user) {
      return user != null ? FirebaseAuthUser(user) : null;
    });
  }

  @override
  Future<void> initialize() async {
    // Firebase Auth is already initialized, just reload current user
    await _firebaseAuth.currentUser?.reload();
  }

  @override
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  @override
  Future<void> reload() async {
    await _firebaseAuth.currentUser?.reload();
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }
}
