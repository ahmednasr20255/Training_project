abstract class AuthEvent {
  const AuthEvent();
}

class AuthEventInitialize extends AuthEvent {
  const AuthEventInitialize();
}

class AuthEventLogin extends AuthEvent {
  final String email;
  final String password;

  const AuthEventLogin({
    required this.email,
    required this.password,
  });

  @override
  String toString() => 'AuthEventLogin(email: $email)';
}

class AuthEventLogout extends AuthEvent {
  const AuthEventLogout();
}

class AuthEventRegister extends AuthEvent {
  final String email;
  final String password;

  const AuthEventRegister({
    required this.email,
    required this.password,
  });

  @override
  String toString() => 'AuthEventRegister(email: $email)';
}

class AuthEventSendEmailVerification extends AuthEvent {
  const AuthEventSendEmailVerification();
}

class AuthEventShouldRegister extends AuthEvent {
  const AuthEventShouldRegister();
}

class AuthEventShouldShowForgotPassword extends AuthEvent {
  const AuthEventShouldShowForgotPassword();
}

class AuthEventForgotPassword extends AuthEvent {
  final String email;

  const AuthEventForgotPassword({
    required this.email,
  });

  @override
  String toString() => 'AuthEventForgotPassword(email: $email)';
}

class AuthEventNavigateToLogin extends AuthEvent {
  const AuthEventNavigateToLogin();
}