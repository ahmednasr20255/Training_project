import 'package:firebase_auth/firebase_auth.dart' show User;

/// Represents an authenticated user in the application
/// 
/// This class wraps the underlying authentication provider's user object
/// and exposes only the necessary properties needed by the application.
class AuthUser {
  /// The unique identifier of the user
  final String id;

  /// Whether the user's email has been verified
  final bool isEmailVerified;

  /// The user's email address (optional)
  final String? email;

  /// The user's display name (optional)
  final String? displayName;

  const AuthUser({
    required this.id,
    required this.isEmailVerified,
    this.email,
    this.displayName,
  });

  /// Creates an AuthUser from a Firebase User
  factory AuthUser.fromFirebase(User user) {
    return AuthUser(
      id: user.uid,
      isEmailVerified: user.emailVerified,
      email: user.email,
      displayName: user.displayName,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthUser &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          isEmailVerified == other.isEmailVerified;

  @override
  int get hashCode => id.hashCode ^ isEmailVerified.hashCode;

  @override
  String toString() => 'AuthUser(id: $id, email: $email, verified: $isEmailVerified)';
}
