import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'generic_dialog.dart';

/// Shows an authentication error dialog based on the exception type
/// 
/// Uses generic error messages to avoid revealing specific details
/// about whether email or password was incorrect
Future<void> showAuthErrorDialog({
  required BuildContext context,
  required Exception exception,
  String dialogTitle = 'Authentication Failed',
}) {
  String errorMessage = 'Wrong credentials';
  
  // Parse Firebase error messages
  if (exception is firebase_auth.FirebaseAuthException) {
    final code = exception.code;
    
    // Use generic message for credential-related errors
    if (code == 'user-not-found' || 
        code == 'wrong-password' || 
        code == 'invalid-credential') {
      errorMessage = 'Wrong credentials';
    } else if (code == 'weak-password') {
      errorMessage = 'Password is too weak';
    } else if (code == 'email-already-in-use') {
      errorMessage = 'Email is already in use';
    } else if (code == 'invalid-email') {
      errorMessage = 'Invalid email address';
    } else if (code == 'user-disabled') {
      errorMessage = 'This account has been disabled';
    } else if (code == 'too-many-requests') {
      errorMessage = 'Too many attempts. Please try again later';
    } else if (code == 'operation-not-allowed') {
      errorMessage = 'Email/Password is not enabled';
    } else if (code == 'network-request-failed') {
      errorMessage = 'Network error. Please check your internet connection';
    } else {
      errorMessage = 'Wrong credentials';
    }
  } else {
    // For non-Firebase exceptions, use generic message
    errorMessage = 'Wrong credentials';
  }

  return showGenericDialog<void>(
    context: context,
    title: dialogTitle,
    content: errorMessage,
    options: {
      'OK': null,
    },
  ).then((_) => null);
}
