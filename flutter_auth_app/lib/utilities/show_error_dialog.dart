import 'package:flutter/material.dart';

/// Shows an error dialog to the user with a clear error message
/// 
/// This function displays an AlertDialog with:
/// - A title: "An error occurred"
/// - The error message passed as [text]
/// - An OK button to dismiss the dialog
/// 
/// Usage:
/// ```dart
/// await showErrorDialog(context, 'Wrong password');
/// ```
Future<void> showErrorDialog(
  BuildContext context,
  String text,
) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('An error occurred'),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}
