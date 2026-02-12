import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../services/auth/auth_user.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import 'auth_provider.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthProvider _authProvider;
  StreamSubscription<AuthUser?>? _authStateSubscription;
  AuthUser? _lastKnownUser;

  AuthBloc({required AuthProvider authProvider})
      : _authProvider = authProvider,
        super(const AuthStateUninitialized()) {
    on<AuthEventInitialize>(_onInitialize);
    on<AuthEventLogin>(_onLogin);
    on<AuthEventLogout>(_onLogout);
    on<AuthEventRegister>(_onRegister);
    on<AuthEventSendEmailVerification>(_onSendEmailVerification);
    on<AuthEventShouldRegister>(_onShouldRegister);
    on<AuthEventShouldShowForgotPassword>(_onShouldShowForgotPassword);
    on<AuthEventForgotPassword>(_onForgotPassword);
    on<AuthEventNavigateToLogin>(_onNavigateToLogin);

    _authStateSubscription = _authProvider.authStateChanges.listen((user) {
      final lastEmail = _lastKnownUser?.email;
      final currentEmail = user?.email;
      final userChanged = lastEmail != currentEmail;
      
      final wasLoggedIn = _lastKnownUser != null;
      final isLoggedIn = user != null;
      final loginStatusChanged = wasLoggedIn != isLoggedIn;
      
      if (userChanged || loginStatusChanged) {
        _lastKnownUser = user;
        final currentState = state;
        
        final shouldReinitialize = 
            currentState is! AuthStateUninitialized &&
            currentState is! AuthStateForgotPassword &&
            currentState is! AuthStateRegistering &&
            currentState is! AuthStateShouldShowForgotPassword;
        
        if (shouldReinitialize) {
          if (user == null) {
            if (currentState is! AuthStateLoggedOut) {
              add(const AuthEventInitialize());
            }
          } else {
            add(const AuthEventInitialize());
          }
        }
      }
    });
  }

  Future<void> _onInitialize(
    AuthEventInitialize event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    final currentUser = _authProvider.currentUser;
    
    if (currentState is AuthStateLoggedIn && 
        currentUser != null && 
        currentUser.email == _lastKnownUser?.email &&
        _authProvider.isEmailVerified) {
      return;
    }
    
    if (currentState is AuthStateNeedsVerification && 
        currentUser != null && 
        currentUser.email == _lastKnownUser?.email &&
        !_authProvider.isEmailVerified) {
      return;
    }
    
    if (currentState is AuthStateLoggedOut && 
        currentUser == null && 
        _lastKnownUser == null) {
      return;
    }

    final quickUserCheck = _authProvider.currentUser;
    if (quickUserCheck == null && _lastKnownUser == null) {
      if (currentState is AuthStateLoggedOut && currentState.hasSentEmail) {
        emit(const AuthStateLoggedOut(hasSentEmail: true));
      } else {
        emit(const AuthStateLoggedOut());
      }
      return;
    }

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

      if (_authProvider.isEmailVerified) {
        emit(AuthStateLoggedIn(user));
      } else {
        emit(AuthStateNeedsVerification(user));
      }
    } catch (e) {
      emit(AuthStateLoggedOut(
        exception: e is Exception ? e : Exception(e.toString()),
      ));
    }
  }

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
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthStateLoggedOut(exception: e));
    } catch (e) {
      emit(AuthStateLoggedOut(exception: e is Exception ? e : Exception(e.toString())));
    }
  }

  Future<void> _onLogout(
    AuthEventLogout event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authProvider.logout();
    } catch (e) {
      emit(AuthStateLoggedOut(exception: e is Exception ? e : Exception(e.toString())));
    }
  }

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
      
      await _authProvider.sendEmailVerification();
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthStateLoggedOut(exception: e));
    } catch (e) {
      emit(AuthStateLoggedOut(exception: e is Exception ? e : Exception(e.toString())));
    }
  }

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
        await _authProvider.reload();
        add(const AuthEventInitialize());
      } catch (e) {
        emit(AuthStateLoggedOut(exception: e is Exception ? e : Exception(e.toString())));
      }
    }
  }

  void _onShouldRegister(
    AuthEventShouldRegister event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthStateRegistering());
  }

  void _onShouldShowForgotPassword(
    AuthEventShouldShowForgotPassword event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthStateShouldShowForgotPassword());
  }

  Future<void> _onForgotPassword(
    AuthEventForgotPassword event,
    Emitter<AuthState> emit,
  ) async {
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
      emit(const AuthStateLoggedOut(hasSentEmail: true));
    } on firebase_auth.FirebaseAuthException catch (e) {
      emit(AuthStateForgotPassword(exception: e));
    } catch (e) {
      emit(AuthStateForgotPassword(
        exception: e is Exception ? e : Exception(e.toString()),
      ));
    }
  }

  void _onNavigateToLogin(
    AuthEventNavigateToLogin event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthStateLoggedOut());
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
