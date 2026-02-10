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
import 'views/register_view.dart';
import 'views/verify_email_view.dart';
import 'dashboard_page.dart';
import 'views/notes/new_note_view.dart';
import 'views/counter/counter_view.dart';
import 'utilities/dialogs/loading_dialog.dart';
import 'utilities/dialogs/auth_error_dialog.dart';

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
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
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
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Use microtask to defer dialog operations until after current build cycle
        Future.microtask(() {
          if (!context.mounted) return;

          // Handle loading dialog (only for non-uninitialized states)
          // Uninitialized state shows its own loading UI
          if (state.isLoading &&
              state.loadingText != null &&
              state is! AuthStateUninitialized) {
            // Check if dialog is already showing
            final navigator = Navigator.of(context, rootNavigator: true);
            if (!navigator.canPop()) {
              LoadingDialog.show(context: context, text: state.loadingText!);
            }
          } else if (!state.isLoading && state is! AuthStateUninitialized) {
            // Only hide if not uninitialized state
            LoadingDialog.hide(context);
          }

          // Handle error dialogs
          if (state is AuthStateLoggedOut && state.exception != null) {
            if (!context.mounted) return;

            // Hide loading dialog first if showing
            LoadingDialog.hide(context);

            // Determine dialog title based on context
            String dialogTitle = 'Authentication Failed';

            showAuthErrorDialog(
              context: context,
              exception: state.exception!,
              dialogTitle: dialogTitle,
            );
          }
        });
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (previous, current) {
          // Always rebuild to ensure UI is shown
          return true;
        },
        builder: (context, state) {
          // Loading state (uninitialized) - show loading indicator
          if (state is AuthStateUninitialized) {
            return Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      state.loadingText ?? 'Loading...',
                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          }

          // User should see registration view
          if (state is AuthStateShouldRegister) {
            return const RegisterView();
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

          // Fallback - always show something
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Initializing...',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
