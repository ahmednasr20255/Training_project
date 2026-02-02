import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'auth_user.dart';

/// Firebase implementation of AuthUser interface
class FirebaseAuthUser implements AuthUser {
  final firebase_auth.User _user;

  FirebaseAuthUser(this._user);

  @override
  String get email => _user.email ?? '';

  /// Get the underlying Firebase User
  firebase_auth.User get firebaseUser => _user;
}
