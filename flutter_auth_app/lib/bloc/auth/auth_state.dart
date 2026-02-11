import '../../services/auth/auth_user.dart';

/// Abstract base class for authentication states
abstract class AuthState {
  /// Whether an operation is currently loading
  final bool isLoading;
  
  /// Optional loading text to display
  final String? loadingText;

  const AuthState({
    this.isLoading = false,
    this.loadingText,
  });
}

/// State when authentication is not yet initialized
class AuthStateUninitialized extends AuthState {
  const AuthStateUninitialized({
    super.isLoading = false,
    super.loadingText,
  });
}

/// State when user is logged out (not authenticated)
class AuthStateLoggedOut extends AuthState {
  /// Optional exception that occurred during authentication
  final Exception? exception;
  
  /// Whether a password reset email was successfully sent
  final bool hasSentEmail;

  const AuthStateLoggedOut({
    this.exception,
    this.hasSentEmail = false,
    super.isLoading = false,
    super.loadingText,
  });

  @override
  String toString() => 'AuthStateLoggedOut(exception: $exception, hasSentEmail: $hasSentEmail, isLoading: $isLoading)';
}

/// State when user is logged in and email is verified
class AuthStateLoggedIn extends AuthState {
  /// The authenticated user
  final AuthUser user;

  const AuthStateLoggedIn(
    this.user, {
    super.isLoading = false,
    super.loadingText,
  });

  @override
  String toString() => 'AuthStateLoggedIn(user: ${user.email}, isLoading: $isLoading)';
}

/// State when user is logged in but email is not verified
class AuthStateNeedsVerification extends AuthState {
  /// The authenticated user (not yet verified)
  final AuthUser user;

  const AuthStateNeedsVerification(
    this.user, {
    super.isLoading = false,
    super.loadingText,
  });

  @override
  String toString() => 'AuthStateNeedsVerification(user: ${user.email}, isLoading: $isLoading)';
}

/// State when user should see the registration view
class AuthStateShouldRegister extends AuthState {
  const AuthStateShouldRegister({
    super.isLoading = false,
    super.loadingText,
  });
}

/// State when user is registering
class AuthStateRegistering extends AuthState {
  const AuthStateRegistering({
    super.isLoading = false,
    super.loadingText,
  });
}

/// State for forgot password flow
class AuthStateForgotPassword extends AuthState {
  /// Whether the password reset email has been sent
  final bool hasSentEmail;
  
  /// Optional exception that occurred during password reset
  final Exception? exception;

  const AuthStateForgotPassword({
    this.hasSentEmail = false,
    this.exception,
    super.isLoading = false,
    super.loadingText,
  });

  @override
  String toString() => 'AuthStateForgotPassword(hasSentEmail: $hasSentEmail, exception: $exception)';
}

/// State when user should see the forgot password view
class AuthStateShouldShowForgotPassword extends AuthState {
  const AuthStateShouldShowForgotPassword({
    super.isLoading = false,
    super.loadingText,
  });
}
