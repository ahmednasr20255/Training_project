import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:developer' as devtools;
import '../../constants/routes.dart';
import '../../services/auth/auth_service.dart';
import '../../models/menu_action.dart';
import '../../utilities/show_logout_dialog.dart';

class NotesView extends StatefulWidget {
  const NotesView({super.key});

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  final _authService = AuthService();

  Future<void> _handleMenuAction(MenuAction action) async {
    switch (action) {
      case MenuAction.logout:
        await _handleLogout();
        break;
      case MenuAction.settings:
        if (mounted) {
          Navigator.of(context).pushNamed(settingsRoute);
        }
        break;
      case MenuAction.profile:
        if (mounted) {
          Navigator.of(context).pushNamed(profileRoute);
        }
        break;
    }
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showLogoutDialog(context);
    if (shouldLogout && mounted) {
      try {
        await _authService.logout();
        if (mounted) {
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(loginRoute, (_) => false);
        }
      } catch (e) {
        devtools.log('Error during logout: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error signing out. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _handleBack() {
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notes'),
          leading: IconButton(
            onPressed: _handleBack,
            icon: const Icon(Icons.arrow_back),
          ),
          actions: [
            IconButton(
              onPressed: () => _handleMenuAction(MenuAction.profile),
              icon: const Icon(Icons.person),
              tooltip: 'Profile',
            ),
            IconButton(
              onPressed: () => _handleMenuAction(MenuAction.settings),
              icon: const Icon(Icons.settings),
              tooltip: 'Settings',
            ),
            IconButton(
              onPressed: () => _handleMenuAction(MenuAction.logout),
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
            ),
          ],
        ),
        body: const Center(child: Text('Welcome to Notes')),
      ),
    );
  }
}
