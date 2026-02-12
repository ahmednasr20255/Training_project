import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../services/auth/auth_user.dart';
import '../../services/auth/firebase_auth_user.dart';

abstract class AuthProvider {
  AuthUser? get currentUser;
  bool get isEmailVerified;
  Stream<AuthUser?> get authStateChanges;
  Future<void> initialize();
  Future<void> login({
    required String email,
    required String password,
  });

  Future<void> logout();
  Future<void> register({
    required String email,
    required String password,
  });

  Future<void> sendEmailVerification();
  Future<void> reload();
  Future<void> sendPasswordResetEmail({required String email});
}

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
