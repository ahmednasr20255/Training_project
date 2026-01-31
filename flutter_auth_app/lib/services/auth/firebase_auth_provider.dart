import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../firebase_options.dart';
import 'auth_provider.dart';
import 'auth_user.dart';
import 'auth_exceptions.dart';
import 'dart:developer' as devtools;

/// Firebase implementation of [BaseAuthProvider]
/// 
/// This class handles all Firebase Authentication operations and converts
/// Firebase-specific exceptions to our custom [AuthException] types.
class FirebaseAuthProvider implements BaseAuthProvider {
  FirebaseAuth? _firebaseAuth;
  final FirebaseAuth? _providedFirebaseAuth;
  bool _isInitialized = false;

  FirebaseAuthProvider({FirebaseAuth? firebaseAuth})
      : _providedFirebaseAuth = firebaseAuth;

  FirebaseAuth get _firebaseAuthInstance {
    _firebaseAuth ??= _providedFirebaseAuth ?? FirebaseAuth.instance;
    return _firebaseAuth!;
  }

  @override
  Future<void> initialize() async {
    if (_isInitialized) {
      devtools.log('FirebaseAuthProvider already initialized');
      return;
    }

    try {
      // Initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        devtools.log('Firebase initialized');
      } else {
        devtools.log('Firebase already initialized');
      }
      
      // Now it's safe to get FirebaseAuth.instance
      _firebaseAuth = _providedFirebaseAuth ?? FirebaseAuth.instance;
      
      _isInitialized = true;
      devtools.log('FirebaseAuthProvider initialized');
    } catch (e) {
      devtools.log('Error initializing Firebase: $e');
      rethrow;
    }
  }

  @override
  AuthUser? get currentUser {
    final user = _firebaseAuthInstance.currentUser;
    return user != null ? AuthUser.fromFirebase(user) : null;
  }

  @override
  Stream<AuthUser?> get authStateChanges {
    return _firebaseAuthInstance.authStateChanges().map((user) {
      return user != null ? AuthUser.fromFirebase(user) : null;
    });
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseAuthInstance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Reload user to get latest emailVerified status
      await userCredential.user?.reload();
      final user = _firebaseAuthInstance.currentUser;

      if (user == null) {
        throw const GenericAuthException('Login failed: No user returned');
      }

      devtools.log('Login successful: ${user.email}');
      return AuthUser.fromFirebase(user);
    } on FirebaseAuthException catch (e) {
      devtools.log('Firebase Auth Error: ${e.code} - ${e.message}');
      throw _convertFirebaseException(e);
    } catch (e) {
      devtools.log('Unexpected error during login: $e');
      throw GenericAuthException('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final userCredential = await _firebaseAuthInstance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Update display name if provided
      if (displayName != null && displayName.isNotEmpty) {
        await userCredential.user?.updateDisplayName(displayName.trim());
      }

      // Reload user data to get updated information
      await userCredential.user?.reload();

      // Send email verification
      await userCredential.user?.sendEmailVerification();

      final user = _firebaseAuthInstance.currentUser;
      if (user == null) {
        throw const GenericAuthException('Registration failed: No user returned');
      }

      devtools.log('Registration successful: ${user.email}');
      return AuthUser.fromFirebase(user);
    } on FirebaseAuthException catch (e) {
      devtools.log('Firebase Auth Error: ${e.code} - ${e.message}');
      throw _convertFirebaseException(e);
    } catch (e) {
      devtools.log('Unexpected error during registration: $e');
      throw GenericAuthException('Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _firebaseAuthInstance.signOut();
      devtools.log('Logout successful');
    } catch (e) {
      devtools.log('Error during logout: $e');
      throw GenericAuthException('Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      final user = _firebaseAuthInstance.currentUser;
      if (user == null) {
        throw const GenericAuthException('No user logged in');
      }

      if (user.emailVerified) {
        devtools.log('Email already verified');
        return;
      }

      await user.sendEmailVerification();
      devtools.log('Verification email sent to ${user.email}');
    } on FirebaseAuthException catch (e) {
      devtools.log('Firebase Auth Error: ${e.code} - ${e.message}');
      throw GenericAuthException('Failed to send verification email: ${e.message ?? e.code}');
    } catch (e) {
      devtools.log('Unexpected error sending verification email: $e');
      throw GenericAuthException('Failed to send verification email: ${e.toString()}');
    }
  }

  @override
  Future<void> reloadUser() async {
    try {
      final user = _firebaseAuthInstance.currentUser;
      if (user != null) {
        await user.reload();
      }
    } catch (e) {
      devtools.log('Error reloading user: $e');
      throw GenericAuthException('Failed to reload user: ${e.toString()}');
    }
  }

  /// Converts FirebaseAuthException to our custom AuthException types
  AuthException _convertFirebaseException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return const UserNotFoundAuthException();
      case 'wrong-password':
      case 'invalid-credential':
        return const WrongPasswordAuthException();
      case 'weak-password':
        return const WeakPasswordAuthException();
      case 'email-already-in-use':
        return const EmailAlreadyInUseAuthException();
      case 'invalid-email':
        return const InvalidEmailAuthException();
      case 'user-disabled':
        return const GenericAuthException('This account has been disabled');
      case 'too-many-requests':
        return const GenericAuthException('Too many attempts. Please try again later');
      case 'operation-not-allowed':
        return const GenericAuthException('Email/Password is not enabled in Firebase Console');
      case 'network-request-failed':
        return const GenericAuthException('Network error. Please check your internet connection');
      default:
        return GenericAuthException(e.message ?? e.code);
    }
  }
}
