import 'package:flutter/material.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'views/register_view.dart';
import 'views/verify_email_view.dart';
import 'views/notes_view.dart';
import 'views/settings_view.dart';
import 'views/profile_view.dart';
import 'constants/routes.dart';
import 'services/auth/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize AuthService (which handles Firebase initialization internally)
  await AuthService().initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Auth App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
      routes: {
        loginRoute: (context) => const LoginPage(),
        registerRoute: (context) => const RegisterView(),
        notesRoute: (context) => const NotesView(),
        dashboardRoute: (context) => const NotesView(),
        verifyEmailRoute: (context) => const VerifyEmailView(),
        settingsRoute: (context) => const SettingsView(),
        profileRoute: (context) => const ProfileView(),
      },
    );
  }
}
