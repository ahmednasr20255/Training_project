import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../services/auth/auth_user.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import 'auth_provider.dart';

/// BLoC for managing authentication state
/// 
/// Handles authentication events and emits appropriate states
/// Uses AuthProvider to abstract Firebase implementation
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthProvider _authProvider;
  StreamSubscription<AuthUser?>? _authStateSubscription;
  AuthUser? _lastKnownUser;

  /// Creates an AuthBloc with the given AuthProvider
  AuthBloc({required AuthProvider authProvider})
      : _authProvider = authProvider,
        super(const AuthStateUninitialized()) {
    // Register event handlers
    on<AuthEventInitialize>(_onInitialize);
    on<AuthEventLogin>(_onLogin);
    on<AuthEventLogout>(_onLogout);
    on<AuthEventRegister>(_onRegister);
    on<AuthEventSendEmailVerification>(_onSendEmailVerification);
    on<AuthEventShouldRegister>(_onShouldRegister);
    on<AuthEventShouldShowForgotPassword>(_onShouldShowForgotPassword);
    on<AuthEventForgotPassword>(_onForgotPassword);

    // Listen to auth state changes and reinitialize to update state
    // Only reinitialize if user actually changed
    _authStateSubscription = _authProvider.authStateChanges.listen((user) {
      // Only reinitialize if user actually changed
      final lastEmail = _lastKnownUser?.email;
      final currentEmail = user?.email;
      final userChanged = lastEmail != currentEmail;
      
      // Also check if user went from logged in to logged out (or vice versa)
      final wasLoggedIn = _lastKnownUser != null;
      final isLoggedIn = user != null;
      final loginStatusChanged = wasLoggedIn != isLoggedIn;
      
      if (userChanged || loginStatusChanged) {
        _lastKnownUser = user;
        final currentState = state;
        
        // Don't reinitialize if we're in special states or already initializing
        final shouldReinitialize = 
            currentState is! AuthStateUninitialized &&
            currentState is! AuthStateForgotPassword &&
            currentState is! AuthStateRegistering &&
            currentState is! AuthStateShouldShowForgotPassword;
        
        if (shouldReinitialize) {
          // If user logged out, go directly to logged out state (no need to initialize)
          if (user == null) {
            // User is not logged in, go to logged out state directly
            // This handles cases like password reset where user is not logged in
            if (currentState is! AuthStateLoggedOut) {
              // We need to emit AuthStateLoggedOut, but we can't emit here
              // So we'll trigger a minimal initialization that will emit logged out
              add(const AuthEventInitialize());
            }
          } else {
            // Trigger initialization to update state based on current auth status
            add(const AuthEventInitialize());
          }
        }
      }
    });
  }

  /// Handles initialization event
  Future<void> _onInitialize(
    AuthEventInitialize event,
    Emitter<AuthState> emit,
  ) async {
    // Don't reinitialize if already in the correct state
    final currentState = state;
    final currentUser = _authProvider.currentUser;
    
    // Check if we're already in the correct state
    if (currentState is AuthStateLoggedIn && 
        currentUser != null && 
        currentUser.email == _lastKnownUser?.email &&
        _authProvider.isEmailVerified) {
      return; // Already logged in and verified
    }
    
    if (currentState is AuthStateNeedsVerification && 
        currentUser != null && 
        currentUser.email == _lastKnownUser?.email &&
        !_authProvider.isEmailVerified) {
      return; // Already in verification state
    }
    
    // If already logged out and user is null, don't reinitialize
    if (currentState is AuthStateLoggedOut && 
        currentUser == null && 
        _lastKnownUser == null) {
      return; // Already logged out
    }

    // Quick check: if user is null and we're transitioning to logged out,
    // go directly to logged out without loading
    final quickUserCheck = _authProvider.currentUser;
    if (quickUserCheck == null && _lastKnownUser == null) {
      // User is definitely not logged in, go to logged out immediately
      // Preserve hasSentEmail if it was set (e.g., after password reset)
      if (currentState is AuthStateLoggedOut && currentState.hasSentEmail) {
        emit(const AuthStateLoggedOut(hasSentEmail: true));
      } else {
        emit(const AuthStateLoggedOut());
      }
      return;
    }

    // Only show loading if not already loading and not already in correct state
    if (currentState is! AuthStateUninitialized || 
        !currentState.isLoading) {
      emit(const AuthStateUninitialized(isLoading: true, loadingText: 'Initializing...'));
    }
    
    try {
      await _authProvider.initialize();
      final user = _authProvider.currentUser;
      _lastKnownUser = user;
      
      if (user == null) {
        emit(const AuthStateLoggedOut());
        return;
      }

      // Check email verification using provider
      if (_authProvider.isEmailVerified) {
        emit(AuthStateLoggedIn(user));
      } else {
        emit(AuthStateNeedsVerification(user));
      }
    } catch (e) {
      // If initialization fails, go to logged out state
      emit(AuthStateLoggedOut(
        exception: e is Exception ? e : Exception(e.toString()),
      ));
    }
  }

  /// Handles login event
  Future<void> _onLogin(
    AuthEventLogin event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthStateLoggedOut(isLoading: true, loadingText: 'Logging in...'));
    try {
      await _authProvider.login(
        email: event.email,
        password: event.password,
      );
      
      // State will be updated by authStateChanges stream
      // No need to emit here as the stream listener will handle it
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthStateLoggedOut(exception: e));
    } catch (e) {
      emit(AuthStateLoggedOut(exception: e is Exception ? e : Exception(e.toString())));
    }
  }

  /// Handles logout event
  Future<void> _onLogout(
    AuthEventLogout event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authProvider.logout();
      // State will be updated by authStateChanges stream
    } catch (e) {
      emit(AuthStateLoggedOut(exception: e is Exception ? e : Exception(e.toString())));
    }
  }

  /// Handles register event
  Future<void> _onRegister(
    AuthEventRegister event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthStateLoggedOut(isLoading: true, loadingText: 'Registering...'));
    
    try {
      await _authProvider.register(
        email: event.email,
        password: event.password,
      );
      
      // Send email verification
      await _authProvider.sendEmailVerification();
      
      // State will be updated by authStateChanges stream
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthStateLoggedOut(exception: e));
    } catch (e) {
      emit(AuthStateLoggedOut(exception: e is Exception ? e : Exception(e.toString())));
    }
  }

  /// Handles send email verification event
  Future<void> _onSendEmailVerification(
    AuthEventSendEmailVerification event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    if (currentState is AuthStateNeedsVerification) {
      emit(AuthStateNeedsVerification(
        currentState.user,
        isLoading: true,
        loadingText: 'Sending verification email...',
      ));
      
      try {
        await _authProvider.sendEmailVerification();
        // Reload user to get updated verification status
        await _authProvider.reload();
        // Reinitialize to check verification status
        add(const AuthEventInitialize());
      } catch (e) {
        // Emit error state
        emit(AuthStateLoggedOut(exception: e is Exception ? e : Exception(e.toString())));
      }
    }
  }

  /// Handles should register event - navigates to registration
  void _onShouldRegister(
    AuthEventShouldRegister event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthStateRegistering());
  }

  /// Handles should show forgot password event - navigates to forgot password view
  void _onShouldShowForgotPassword(
    AuthEventShouldShowForgotPassword event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthStateShouldShowForgotPassword());
  }

  /// Handles forgot password event
  Future<void> _onForgotPassword(
    AuthEventForgotPassword event,
    Emitter<AuthState> emit,
  ) async {
    // Validate email before sending
    if (event.email.isEmpty || !event.email.contains('@')) {
      emit(AuthStateForgotPassword(
        exception: Exception('Please enter a valid email address'),
      ));
      return;
    }

    emit(const AuthStateForgotPassword(
      isLoading: true,
      loadingText: 'Sending password reset email...',
    ));

    try {
      await _authProvider.sendPasswordResetEmail(email: event.email);
      // After sending email successfully, transition to logged out state
      // This ensures the user is redirected to the login page
      emit(const AuthStateLoggedOut(hasSentEmail: true));
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthStateForgotPassword(exception: e));
    } catch (e) {
      emit(AuthStateForgotPassword(
        exception: e is Exception ? e : Exception(e.toString()),
      ));
    }
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
