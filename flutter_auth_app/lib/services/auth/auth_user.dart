/// Abstract interface for authenticated users
/// 
/// This interface provides a common contract for different
/// authentication implementations (Firebase, custom, etc.)
abstract class AuthUser {
  /// The user's email address
  String get email;
}
