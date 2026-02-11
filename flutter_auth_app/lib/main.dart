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
import 'utilities/loading_screen/loading_screen.dart';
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
      child: LoadingScreenProvider(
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
      ),
    );
  }
}

/// Home page that uses BlocBuilder to show views based on AuthState
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        // Use microtask to defer operations until after current build cycle
        Future.microtask(() {
          if (!context.mounted) return;

          // Handle loading screen
          if (state.isLoading && state.loadingText != null) {
            // Show or update loading screen
            if (loadingScreenController.isShowing) {
              // Update text if already showing
              loadingScreenController.updateText(context, state.loadingText!);
            } else {
              // Show loading screen
              loadingScreenController.show(context, text: state.loadingText!);
            }
          } else {
            // Hide loading screen when not loading
            loadingScreenController.hide();
          }

          // Handle error dialogs
          if (state is AuthStateLoggedOut && state.exception != null) {
            if (!context.mounted) return;

            // Hide loading screen first if showing
            loadingScreenController.hide();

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
    );
  }
}
