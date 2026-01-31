import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_auth_app/services/auth/auth_service.dart';
import 'package:flutter_auth_app/services/auth/auth_user.dart';
import 'package:flutter_auth_app/services/auth/auth_exceptions.dart';
import 'package:flutter_auth_app/services/auth/mock_auth_provider.dart';

void main() {
  group('AuthService Tests', () {
    late MockAuthProvider mockProvider;
    late AuthService authService;

    setUp(() {
      // Reset singleton before each test
      AuthService.reset();
      mockProvider = MockAuthProvider();
      authService = AuthService.withProvider(mockProvider);
    });

    tearDown(() {
      mockProvider.dispose();
      AuthService.reset();
    });

    group('Initialization', () {
      test('should initialize successfully', () async {
        await authService.initialize();
        expect(authService.currentUser, isNull);
      });

      test('should throw NotInitializedException if operations called before initialize', () async {
        // Reset to get a fresh service without initialization
        AuthService.reset();
        final uninitializedService = AuthService.withProvider(MockAuthProvider());

        expect(
          () => uninitializedService.currentUser,
          throwsA(isA<NotInitializedException>()),
        );

        expect(
          () => uninitializedService.login(email: 'test@test.com', password: 'password'),
          throwsA(isA<NotInitializedException>()),
        );

        expect(
          () => uninitializedService.register(email: 'test@test.com', password: 'password'),
          throwsA(isA<NotInitializedException>()),
        );

        expect(
          () => uninitializedService.logout(),
          throwsA(isA<NotInitializedException>()),
        );

        expect(
          () => uninitializedService.sendEmailVerification(),
          throwsA(isA<NotInitializedException>()),
        );
      });
    });

    group('User Registration (createUser)', () {
      test('should register a new user successfully', () async {
        await authService.initialize();

        final user = await authService.register(
          email: 'test@example.com',
          password: 'password123',
          displayName: 'Test User',
        );

        expect(user, isNotNull);
        expect(user.email, 'test@example.com');
        expect(user.displayName, 'Test User');
        expect(user.isEmailVerified, false);
        expect(user.id, isNotEmpty);
      });

      test('should register user without display name', () async {
        await authService.initialize();

        final user = await authService.register(
          email: 'test@example.com',
          password: 'password123',
        );

        expect(user, isNotNull);
        expect(user.email, 'test@example.com');
        expect(user.displayName, isNull);
      });

      test('should throw EmailAlreadyInUseAuthException for duplicate email', () async {
        await authService.initialize();

        await authService.register(
          email: 'test@example.com',
          password: 'password123',
        );

        expect(
          () => authService.register(
            email: 'test@example.com',
            password: 'password123',
          ),
          throwsA(isA<EmailAlreadyInUseAuthException>()),
        );
      });

      test('should throw WeakPasswordAuthException for weak password', () async {
        await authService.initialize();

        expect(
          () => authService.register(
            email: 'test@example.com',
            password: '12345', // Less than 6 characters
          ),
          throwsA(isA<WeakPasswordAuthException>()),
        );
      });

      test('should throw InvalidEmailAuthException for invalid email', () async {
        await authService.initialize();

        expect(
          () => authService.register(
            email: 'invalid-email',
            password: 'password123',
          ),
          throwsA(isA<InvalidEmailAuthException>()),
        );
      });

      test('should set currentUser after registration', () async {
        await authService.initialize();

        await authService.register(
          email: 'test@example.com',
          password: 'password123',
        );

        expect(authService.currentUser, isNotNull);
        expect(authService.currentUser?.email, 'test@example.com');
      });
    });

    group('User Login', () {
      setUp(() async {
        await authService.initialize();
        // Register a user for login tests
        await authService.register(
          email: 'test@example.com',
          password: 'password123',
          displayName: 'Test User',
        );
        await authService.logout();
      });

      test('should login successfully with correct credentials', () async {
        final user = await authService.login(
          email: 'test@example.com',
          password: 'password123',
        );

        expect(user, isNotNull);
        expect(user.email, 'test@example.com');
        expect(user.displayName, 'Test User');
      });

      test('should set currentUser after successful login', () async {
        await authService.login(
          email: 'test@example.com',
          password: 'password123',
        );

        expect(authService.currentUser, isNotNull);
        expect(authService.currentUser?.email, 'test@example.com');
      });

      test('should throw UserNotFoundAuthException for non-existent user', () async {
        expect(
          () => authService.login(
            email: 'nonexistent@example.com',
            password: 'password123',
          ),
          throwsA(isA<UserNotFoundAuthException>()),
        );
      });

      test('should throw WrongPasswordAuthException for incorrect password', () async {
        expect(
          () => authService.login(
            email: 'test@example.com',
            password: 'wrongpassword',
          ),
          throwsA(isA<WrongPasswordAuthException>()),
        );
      });

      test('should throw InvalidEmailAuthException for invalid email format', () async {
        expect(
          () => authService.login(
            email: 'invalid-email',
            password: 'password123',
          ),
          throwsA(isA<InvalidEmailAuthException>()),
        );
      });
    });

    group('User Logout', () {
      setUp(() async {
        await authService.initialize();
        await authService.register(
          email: 'test@example.com',
          password: 'password123',
        );
      });

      test('should logout successfully', () async {
        expect(authService.currentUser, isNotNull);

        await authService.logout();

        expect(authService.currentUser, isNull);
      });

      test('should clear currentUser after logout', () async {
        await authService.logout();
        expect(authService.currentUser, isNull);
      });

      test('should allow logout when no user is logged in', () async {
        await authService.logout();
        // Should not throw
        await authService.logout();
        expect(authService.currentUser, isNull);
      });
    });

    group('Email Verification', () {
      setUp(() async {
        await authService.initialize();
        await authService.register(
          email: 'test@example.com',
          password: 'password123',
        );
      });

      test('should send email verification successfully', () async {
        // Should not throw
        await authService.sendEmailVerification();
      });

      test('should throw GenericAuthException when no user is logged in', () async {
        await authService.logout();

        expect(
          () => authService.sendEmailVerification(),
          throwsA(isA<GenericAuthException>()),
        );
      });
    });

    group('Auth State Changes Stream', () {
      test('should provide stream access', () async {
        await authService.initialize();

        final stream = authService.authStateChanges;
        expect(stream, isNotNull);
      });

      test('should emit user after registration', () async {
        await authService.initialize();

        AuthUser? emittedUser;
        final stream = authService.authStateChanges;
        final subscription = stream.listen((user) {
          emittedUser = user;
        });

        await authService.register(
          email: 'test@example.com',
          password: 'password123',
        );

        // Wait a bit for the stream to emit
        await Future.delayed(const Duration(milliseconds: 150));

        expect(authService.currentUser, isNotNull);
        expect(emittedUser, isNotNull);
        expect(emittedUser?.email, 'test@example.com');
        subscription.cancel();
      });

      test('should emit null after logout', () async {
        await authService.initialize();

        await authService.register(
          email: 'test@example.com',
          password: 'password123',
        );

        AuthUser? emittedUser;
        final stream = authService.authStateChanges;
        final subscription = stream.listen((user) {
          emittedUser = user;
        });

        await authService.logout();

        // Wait a bit for the stream to emit
        await Future.delayed(const Duration(milliseconds: 100));

        expect(authService.currentUser, isNull);
        expect(emittedUser, isNull);
        subscription.cancel();
      });
    });

    group('Reload User', () {
      setUp(() async {
        await authService.initialize();
        await authService.register(
          email: 'test@example.com',
          password: 'password123',
        );
      });

      test('should reload user successfully', () async {
        await authService.reloadUser();
        expect(authService.currentUser, isNotNull);
      });

      test('should not throw when no user is logged in', () async {
        await authService.logout();
        // Should not throw
        await authService.reloadUser();
      });
    });

    group('Integration Tests', () {
      test('should handle complete user flow: register -> login -> logout', () async {
        await authService.initialize();

        // Register
        final registeredUser = await authService.register(
          email: 'test@example.com',
          password: 'password123',
          displayName: 'Test User',
        );
        expect(registeredUser.email, 'test@example.com');
        expect(authService.currentUser, isNotNull);

        // Logout
        await authService.logout();
        expect(authService.currentUser, isNull);

        // Login
        final loggedInUser = await authService.login(
          email: 'test@example.com',
          password: 'password123',
        );
        expect(loggedInUser.email, 'test@example.com');
        expect(authService.currentUser, isNotNull);

        // Logout again
        await authService.logout();
        expect(authService.currentUser, isNull);
      });

      test('should maintain user state across operations', () async {
        await authService.initialize();

        await authService.register(
          email: 'test@example.com',
          password: 'password123',
          displayName: 'Test User',
        );

        final user1 = authService.currentUser;
        await authService.reloadUser();
        final user2 = authService.currentUser;

        expect(user1?.id, user2?.id);
        expect(user1?.email, user2?.email);
      });
    });
  });
}
