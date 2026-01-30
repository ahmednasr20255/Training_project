import 'package:flutter/material.dart';
import 'login_page.dart';
import 'views/verify_email_view.dart';
import 'views/notes_view.dart';
import 'services/auth/auth_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Get current user
        final user = snapshot.data;

        // Case 1: User not logged in
        if (user == null) {
          return const LoginPage();
        }

        // Case 2: User logged in but email not verified
        if (!user.isEmailVerified) {
          return const VerifyEmailView();
        }

        // Case 3: User logged in and email verified
        return const NotesView();
      },
    );
  }
}
