import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'views/login_view.dart';
import 'views/verify_email_view.dart';
import 'dashboard_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: Colors.grey[50],
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Get current user
        final user = snapshot.data;

        // Case 1: User not logged in
        if (user == null) {
          return const LoginView();
        }

        // Case 2: User logged in but email not verified
        if (!user.emailVerified) {
          return const VerifyEmailView();
        }

        // Case 3: User logged in and email verified
        return const DashboardPage();
      },
    );
  }
}
