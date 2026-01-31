/// Base exception class for all authentication-related errors
abstract class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Thrown when a user is not found during login
class UserNotFoundAuthException extends AuthException {
  const UserNotFoundAuthException([super.message = 'User not found. Please register first']);
}

/// Thrown when the provided password is incorrect
class WrongPasswordAuthException extends AuthException {
  const WrongPasswordAuthException([super.message = 'Wrong password']);
}

/// Thrown when the password is too weak during registration
class WeakPasswordAuthException extends AuthException {
  const WeakPasswordAuthException([super.message = 'Password is too weak']);
}

/// Thrown when trying to register with an email that's already in use
class EmailAlreadyInUseAuthException extends AuthException {
  const EmailAlreadyInUseAuthException([super.message = 'Email is already in use']);
}

/// Thrown when the provided email is invalid
class InvalidEmailAuthException extends AuthException {
  const InvalidEmailAuthException([super.message = 'Invalid email address']);
}

/// Thrown for any other authentication-related errors
class GenericAuthException extends AuthException {
  const GenericAuthException([super.message = 'An authentication error occurred']);
}

/// Thrown when an operation is attempted before the provider is initialized
class NotInitializedException extends AuthException {
  const NotInitializedException([super.message = 'Auth provider not initialized. Call initialize() first.']);
}