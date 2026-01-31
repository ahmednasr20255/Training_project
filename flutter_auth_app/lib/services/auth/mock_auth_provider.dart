import 'dart:async';
import 'auth_provider.dart';
import 'auth_user.dart';
import 'auth_exceptions.dart';

/// Mock implementation of [BaseAuthProvider] for testing purposes
/// 
/// This provider simulates authentication behavior without requiring Firebase.
/// It maintains an internal state of users and authentication status.
class MockAuthProvider implements BaseAuthProvider {
  bool _isInitialized = false;
  AuthUser? _user;
  final StreamController<AuthUser?> _authStateController =
      StreamController<AuthUser?>.broadcast();

  // Internal storage for registered users
  final Map<String, _MockUserData> _users = {};

  @override
  Future<void> initialize() async {
    // Simulate async initialization delay
    await Future.delayed(const Duration(milliseconds: 50));
    _isInitialized = true;
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw const NotInitializedException();
    }
  }

  @override
  AuthUser? get currentUser {
    _ensureInitialized();
    return _user;
  }

  @override
  Stream<AuthUser?> get authStateChanges {
    _ensureInitialized();
    return _authStateController.stream;
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    _ensureInitialized();

    // Simulate async delay
    await Future.delayed(const Duration(milliseconds: 100));

    // Validate email format
    if (!email.contains('@') || !email.contains('.')) {
      throw const InvalidEmailAuthException();
    }

    // Check if user exists
    final userData = _users[email.toLowerCase()];
    if (userData == null) {
      throw const UserNotFoundAuthException();
    }

    // Check password
    if (userData.password != password) {
      throw const WrongPasswordAuthException();
    }

    // Create and set current user
    _user = AuthUser(
      id: userData.id,
      isEmailVerified: userData.isEmailVerified,
      email: email,
      displayName: userData.displayName,
    );

    // Emit auth state change
    _authStateController.add(_user);

    return _user!;
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _ensureInitialized();

    // Simulate async delay
    await Future.delayed(const Duration(milliseconds: 100));

    // Validate email format
    if (!email.contains('@') || !email.contains('.')) {
      throw const InvalidEmailAuthException();
    }

    // Check if email already exists
    if (_users.containsKey(email.toLowerCase())) {
      throw const EmailAlreadyInUseAuthException();
    }

    // Validate password strength
    if (password.length < 6) {
      throw const WeakPasswordAuthException();
    }

    // Create new user
    final userId = 'mock_user_${_users.length + 1}';
    _users[email.toLowerCase()] = _MockUserData(
      id: userId,
      email: email,
      password: password,
      displayName: displayName,
      isEmailVerified: false,
    );

    // Create and set current user
    _user = AuthUser(
      id: userId,
      isEmailVerified: false,
      email: email,
      displayName: displayName,
    );

    // Emit auth state change
    _authStateController.add(_user);

    return _user!;
  }

  @override
  Future<void> logout() async {
    _ensureInitialized();

    // Simulate async delay
    await Future.delayed(const Duration(milliseconds: 50));

    _user = null;
    _authStateController.add(null);
  }

  @override
  Future<void> sendEmailVerification() async {
    _ensureInitialized();

    if (_user == null) {
      throw const GenericAuthException('No user logged in');
    }

    // Simulate async delay
    await Future.delayed(const Duration(milliseconds: 100));

    // In a real scenario, this would send an email
    // For mock, we just simulate the action
  }

  @override
  Future<void> reloadUser() async {
    _ensureInitialized();

    if (_user == null) {
      return;
    }

    // Simulate async delay
    await Future.delayed(const Duration(milliseconds: 50));

    // Reload user data from internal storage
    final userData = _users[_user!.email?.toLowerCase()];
    if (userData != null) {
      _user = AuthUser(
        id: userData.id,
        isEmailVerified: userData.isEmailVerified,
        email: _user!.email,
        displayName: userData.displayName,
      );
      _authStateController.add(_user);
    }
  }

  /// Helper method to verify a user's email (for testing purposes)
  void verifyUserEmail(String email) {
    final userData = _users[email.toLowerCase()];
    if (userData != null) {
      userData.isEmailVerified = true;
      if (_user?.email?.toLowerCase() == email.toLowerCase()) {
        _user = AuthUser(
          id: _user!.id,
          isEmailVerified: true,
          email: _user!.email,
          displayName: _user!.displayName,
        );
        _authStateController.add(_user);
      }
    }
  }

  /// Helper method to clear all users (for testing purposes)
  void clearUsers() {
    _users.clear();
    _user = null;
    _authStateController.add(null);
  }

  /// Dispose resources
  void dispose() {
    _authStateController.close();
  }
}

/// Internal data structure for mock users
class _MockUserData {
  final String id;
  final String email;
  final String password;
  final String? displayName;
  bool isEmailVerified;

  _MockUserData({
    required this.id,
    required this.email,
    required this.password,
    this.displayName,
    this.isEmailVerified = false,
  });
}
