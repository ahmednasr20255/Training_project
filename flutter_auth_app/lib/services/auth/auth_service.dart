import 'auth_provider.dart';
import 'auth_user.dart';
import 'auth_exceptions.dart';
import 'firebase_auth_provider.dart';

/// Singleton service that provides authentication functionality
/// 
/// This service acts as a facade over the authentication provider,
/// making it easy to switch between different providers (Firebase, AWS, etc.)
/// without changing the rest of the application code.
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  late final BaseAuthProvider _provider;

  /// Initialize the auth service with a provider
  /// 
  /// By default, uses FirebaseAuthProvider
  Future<void> initialize({BaseAuthProvider? provider}) async {
    _provider = provider ?? FirebaseAuthProvider();
    await _provider.initialize();
  }

  /// Get the current authenticated user, or null if not logged in
  AuthUser? get currentUser => _provider.currentUser;

  /// Stream of authentication state changes
  /// 
  /// Emits null when user logs out, and AuthUser when user logs in
  Stream<AuthUser?> get authStateChanges => _provider.authStateChanges;

  /// Log in with email and password
  /// 
  /// Throws [UserNotFoundAuthException] if user doesn't exist
  /// Throws [WrongPasswordAuthException] if password is incorrect
  /// Throws [InvalidEmailAuthException] if email is invalid
  /// Throws [GenericAuthException] for other errors
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    return await _provider.login(
      email: email,
      password: password,
    );
  }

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
  }) async {
    return await _provider.register(
      email: email,
      password: password,
      displayName: displayName,
    );
  }

  /// Log out the current user
  Future<void> logout() async {
    await _provider.logout();
  }

  /// Send email verification to the current user
  /// 
  /// Throws [GenericAuthException] if sending fails
  Future<void> sendEmailVerification() async {
    await _provider.sendEmailVerification();
  }

  /// Reload the current user's data from the server
  /// 
  /// Useful after email verification to get updated emailVerified status
  Future<void> reloadUser() async {
    await _provider.reloadUser();
  }
}
