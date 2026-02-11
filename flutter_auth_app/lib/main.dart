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
import 'views/forgot_password_view.dart';
import 'views/verify_email_view.dart';
import 'dashboard_page.dart';
import 'views/notes/new_note_view.dart';
import 'views/counter/counter_view.dart';
import 'utilities/loading_screen/loading_screen.dart';
import 'utilities/dialogs/auth_error_dialog.dart';
import 'utilities/dialogs/generic_dialog.dart';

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

          // Handle password reset success
          if (state is AuthStateLoggedOut && state.hasSentEmail) {
            if (!context.mounted) return;

            // Hide loading screen first if showing
            loadingScreenController.hide();

            // Show success dialog
            showGenericDialog<void>(
              context: context,
              title: 'Password Reset Email Sent',
              content:
                  'Password reset email has been sent successfully. Please check your email inbox and follow the instructions to reset your password. After resetting, you can login with your new password.',
              options: {'OK': null},
            );
          }

          // Handle forgot password errors (errors are handled in ForgotPasswordView)
          if (state is AuthStateForgotPassword && state.exception != null) {
            // Hide loading screen - error will be shown in ForgotPasswordView
            loadingScreenController.hide();
          }
        });
      },
      buildWhen: (previous, current) {
        // Only rebuild if state actually changed
        // This prevents unnecessary rebuilds

        // Always rebuild if state type changed
        if (previous.runtimeType != current.runtimeType) {
          return true;
        }

        // For same type states, check if meaningful properties changed
        if (previous is AuthStateLoggedOut && current is AuthStateLoggedOut) {
          return previous.exception != current.exception ||
              previous.isLoading != current.isLoading ||
              previous.hasSentEmail != current.hasSentEmail;
        }

        if (previous is AuthStateLoggedIn && current is AuthStateLoggedIn) {
          return previous.user.email != current.user.email ||
              previous.isLoading != current.isLoading;
        }

        if (previous is AuthStateNeedsVerification &&
            current is AuthStateNeedsVerification) {
          return previous.user.email != current.user.email ||
              previous.isLoading != current.isLoading;
        }

        if (previous is AuthStateForgotPassword &&
            current is AuthStateForgotPassword) {
          return previous.hasSentEmail != current.hasSentEmail ||
              previous.exception != current.exception ||
              previous.isLoading != current.isLoading;
        }

        if (previous is AuthStateUninitialized &&
            current is AuthStateUninitialized) {
          return previous.isLoading != current.isLoading ||
              previous.loadingText != current.loadingText;
        }

        if (previous is AuthStateRegistering &&
            current is AuthStateRegistering) {
          return previous.isLoading != current.isLoading ||
              previous.loadingText != current.loadingText;
        }

        if (previous is AuthStateShouldRegister &&
            current is AuthStateShouldRegister) {
          return previous.isLoading != current.isLoading ||
              previous.loadingText != current.loadingText;
        }

        // Rebuild if loading state changed
        return previous.isLoading != current.isLoading ||
            previous.loadingText != current.loadingText;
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
        if (state is AuthStateRegistering) {
          return const RegisterView();
        }

        // User should see forgot password view
        if (state is AuthStateShouldShowForgotPassword) {
          return const ForgotPasswordView();
        }

        // User should see forgot password view (when in forgot password flow)
        if (state is AuthStateForgotPassword && !state.hasSentEmail) {
          return const ForgotPasswordView();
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
