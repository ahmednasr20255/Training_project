import 'package:flutter/material.dart';

/// A reusable loading dialog with a circular progress indicator and customizable text
/// 
/// This dialog cannot be dismissed by tapping outside or using the back button
class LoadingDialog extends StatelessWidget {
  /// The text to display below the progress indicator
  final String text;

  const LoadingDialog({
    super.key,
    required this.text,
  });

  /// Shows the loading dialog
  static void show({
    required BuildContext context,
    required String text,
  }) {
    showDialog<void>(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      barrierColor: Colors.black54, // Semi-transparent black background
      builder: (context) => LoadingDialog(text: text),
    );
  }

  /// Hides the loading dialog
  static void hide(BuildContext context) {
    // Use post frame callback to avoid Navigator lock issues
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = Navigator.of(context, rootNavigator: true);
      if (navigator.canPop()) {
        navigator.pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent dismissing with back button
      child: Dialog(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 24),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
