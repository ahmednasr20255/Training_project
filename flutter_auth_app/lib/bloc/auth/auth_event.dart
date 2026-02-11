/// Abstract base class for authentication events
abstract class AuthEvent {
  const AuthEvent();
}

/// Event to initialize authentication state
class AuthEventInitialize extends AuthEvent {
  const AuthEventInitialize();
}

/// Event to login with email and password
class AuthEventLogin extends AuthEvent {
  /// The user's email address
  final String email;

  /// The user's password
  final String password;

  const AuthEventLogin({
    required this.email,
    required this.password,
  });

  @override
  String toString() => 'AuthEventLogin(email: $email)';
}

/// Event to logout the current user
class AuthEventLogout extends AuthEvent {
  const AuthEventLogout();
}

/// Event to register a new user with email and password
class AuthEventRegister extends AuthEvent {
  /// The user's email address
  final String email;

  /// The user's password
  final String password;

  const AuthEventRegister({
    required this.email,
    required this.password,
  });

  @override
  String toString() => 'AuthEventRegister(email: $email)';
}

/// Event to send email verification
class AuthEventSendEmailVerification extends AuthEvent {
  const AuthEventSendEmailVerification();
}

/// Event to navigate to registration view
class AuthEventShouldRegister extends AuthEvent {
  const AuthEventShouldRegister();
}

/// Event to navigate to forgot password view
class AuthEventShouldShowForgotPassword extends AuthEvent {
  const AuthEventShouldShowForgotPassword();
}

/// Event to send password reset email
class AuthEventForgotPassword extends AuthEvent {
  /// The user's email address
  final String email;

  const AuthEventForgotPassword({
    required this.email,
  });

  @override
  String toString() => 'AuthEventForgotPassword(email: $email)';
}