import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/auth/auth_provider.dart';
import 'constants/routes.dart';
import 'login_page.dart';
import 'views/verify_email_view.dart';
import 'dashboard_page.dart';
import 'views/notes/new_note_view.dart';
import 'views/counter/counter_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AuthBloc(authProvider: FirebaseAuthProvider())
            ..add(const AuthEventInitialize()),
      child: MaterialApp(
        title: 'Flutter Auth App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const HomePage(),
        routes: {
          Routes.newNoteRoute: (context) => const NewNoteView(),
          Routes.counterRoute: (context) => const CounterView(),
        },
      ),
    );
  }
}

/// Home page that uses BlocBuilder to show views based on AuthState
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        // Loading state
        if (state is AuthStateUninitialized || state is AuthStateLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // User not logged in
        if (state is AuthStateLoggedOut) {
          return const LoginPage();
        }

        // User logged in but email not verified
        if (state is AuthStateNeedsVerification) {
          return const VerifyEmailView();
        }

        // User logged in and email verified
        if (state is AuthStateLoggedIn) {
          return const DashboardPage();
        }

        // Registering state - show loading
        if (state is AuthStateRegistering) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Fallback
        return const Scaffold(body: Center(child: Text('Unexpected state')));
      },
    );
  }
}
