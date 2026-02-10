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

    // Listen to auth state changes and reinitialize to update state
    _authStateSubscription = _authProvider.authStateChanges.listen((user) {
      // Trigger initialization to update state based on current auth status
      add(const AuthEventInitialize());
    });
  }

  /// Handles initialization event
  Future<void> _onInitialize(
    AuthEventInitialize event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthStateUninitialized(isLoading: true, loadingText: 'Initializing...'));
    await _authProvider.initialize();
    final user = _authProvider.currentUser;
    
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
    emit(const AuthStateShouldRegister());
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
