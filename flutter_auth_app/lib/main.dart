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

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        Future.microtask(() {
          if (!context.mounted) return;

          if (state.isLoading && state.loadingText != null) {
            if (loadingScreenController.isShowing) {
              loadingScreenController.updateText(context, state.loadingText!);
            } else {
              loadingScreenController.show(context, text: state.loadingText!);
            }
          } else {
            loadingScreenController.hide();
          }

          if (state is AuthStateLoggedOut && state.exception != null) {
            if (!context.mounted) return;
            loadingScreenController.hide();
            showAuthErrorDialog(
              context: context,
              exception: state.exception!,
              dialogTitle: 'Authentication Failed',
            );
          }

          if (state is AuthStateLoggedOut && state.hasSentEmail) {
            if (!context.mounted) return;
            loadingScreenController.hide();
            showGenericDialog<void>(
              context: context,
              title: 'Password Reset Email Sent',
              content:
                  'Password reset email has been sent successfully. Please check your email inbox and follow the instructions to reset your password. After resetting, you can login with your new password.',
              options: {'OK': null},
            );
          }

          if (state is AuthStateForgotPassword && state.exception != null) {
            loadingScreenController.hide();
          }
        });
      },
      buildWhen: (previous, current) {
        if (previous.runtimeType != current.runtimeType) {
          return true;
        }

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

        return previous.isLoading != current.isLoading ||
            previous.loadingText != current.loadingText;
      },
      builder: (context, state) {
        if (state is AuthStateUninitialized) {
          return Scaffold(
            backgroundColor: const Color(0xFF6A1B9A),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.loadingText ?? 'Loading...',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is AuthStateRegistering) {
          return const RegisterView();
        }

        if (state is AuthStateShouldShowForgotPassword) {
          return const ForgotPasswordView();
        }

        if (state is AuthStateForgotPassword && !state.hasSentEmail) {
          return const ForgotPasswordView();
        }

        if (state is AuthStateLoggedOut) {
          return const LoginPage();
        }

        if (state is AuthStateNeedsVerification) {
          return const VerifyEmailView();
        }

        if (state is AuthStateLoggedIn) {
          return const DashboardPage();
        }

        return Scaffold(
          backgroundColor: const Color(0xFF6A1B9A),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Initializing...',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
