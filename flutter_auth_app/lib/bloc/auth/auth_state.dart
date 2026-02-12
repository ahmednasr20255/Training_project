import '../../services/auth/auth_user.dart';

abstract class AuthState {
  final bool isLoading;
  final String? loadingText;

  const AuthState({
    this.isLoading = false,
    this.loadingText,
  });
}

class AuthStateUninitialized extends AuthState {
  const AuthStateUninitialized({
    super.isLoading = false,
    super.loadingText,
  });
}

class AuthStateLoggedOut extends AuthState {
  final Exception? exception;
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

class AuthStateLoggedIn extends AuthState {
  final AuthUser user;

  const AuthStateLoggedIn(
    this.user, {
    super.isLoading = false,
    super.loadingText,
  });

  @override
  String toString() => 'AuthStateLoggedIn(user: ${user.email}, isLoading: $isLoading)';
}

class AuthStateNeedsVerification extends AuthState {
  final AuthUser user;

  const AuthStateNeedsVerification(
    this.user, {
    super.isLoading = false,
    super.loadingText,
  });

  @override
  String toString() => 'AuthStateNeedsVerification(user: ${user.email}, isLoading: $isLoading)';
}

class AuthStateShouldRegister extends AuthState {
  const AuthStateShouldRegister({
    super.isLoading = false,
    super.loadingText,
  });
}

class AuthStateRegistering extends AuthState {
  const AuthStateRegistering({
    super.isLoading = false,
    super.loadingText,
  });
}

class AuthStateForgotPassword extends AuthState {
  final bool hasSentEmail;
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

class AuthStateShouldShowForgotPassword extends AuthState {
  const AuthStateShouldShowForgotPassword({
    super.isLoading = false,
    super.loadingText,
  });
}
