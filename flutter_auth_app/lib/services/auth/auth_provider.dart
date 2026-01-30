import 'auth_user.dart';
import 'auth_exceptions.dart';

/// Abstract class defining the interface for authentication providers
/// 
/// This allows the application to work with different authentication backends
/// (Firebase, AWS Cognito, etc.) without changing the business logic.
abstract class BaseAuthProvider {
  /// Initialize the authentication provider
  Future<void> initialize();

  /// Get the current authenticated user, or null if not logged in
  AuthUser? get currentUser;

  /// Stream of authentication state changes
  Stream<AuthUser?> get authStateChanges;

  /// Log in with email and password
  /// 
  /// Throws [UserNotFoundAuthException] if user doesn't exist
  /// Throws [WrongPasswordAuthException] if password is incorrect
  /// Throws [InvalidEmailAuthException] if email is invalid
  /// Throws [GenericAuthException] for other errors
  Future<AuthUser> login({
    required String email,
    required String password,
  });

  /// Register a new user with email and password
  /// 
  /// Throws [WeakPasswordAuthException] if password is too weak
  /// Throws [EmailAlreadyInUseAuthException] if email is already registered
  /// Throws [InvalidEmailAuthException] if email is invalid
  /// Throws [GenericAuthException] for other errors
  Future<AuthUser> register({
    required String email,
    required String password,
    String? displayName,
  });

  /// Log out the current user
  Future<void> logout();

  /// Send email verification to the current user
  /// 
  /// Throws [GenericAuthException] if sending fails
  Future<void> sendEmailVerification();

  /// Reload the current user's data from the server
  Future<void> reloadUser();
}
