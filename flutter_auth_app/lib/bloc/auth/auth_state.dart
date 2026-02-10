import '../../services/auth/auth_user.dart';

/// Abstract base class for authentication states
abstract class AuthState {
  const AuthState();
}

/// State when authentication is not yet initialized
class AuthStateUninitialized extends AuthState {
  const AuthStateUninitialized();
}

/// State when user is logged out (not authenticated)
class AuthStateLoggedOut extends AuthState {
  /// Whether the logout was due to an error
  final bool isLoading;
  final String? exception;

  const AuthStateLoggedOut({
    this.isLoading = false,
    this.exception,
  });

  @override
  String toString() => 'AuthStateLoggedOut(isLoading: $isLoading, exception: $exception)';
}

/// State when user is logged in and email is verified
class AuthStateLoggedIn extends AuthState {
  /// The authenticated user
  final AuthUser user;

  const AuthStateLoggedIn(this.user);

  @override
  String toString() => 'AuthStateLoggedIn(user: ${user.email})';
}

/// State when authentication operation is in progress
class AuthStateLoading extends AuthState {
  const AuthStateLoading();
}

/// State when user is logged in but email is not verified
class AuthStateNeedsVerification extends AuthState {
  /// The authenticated user (not yet verified)
  final AuthUser user;

  const AuthStateNeedsVerification(this.user);

  @override
  String toString() => 'AuthStateNeedsVerification(user: ${user.email})';
}

/// State when user registration is in progress
class AuthStateRegistering extends AuthState {
  const AuthStateRegistering();
}
