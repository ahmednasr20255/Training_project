import 'package:flutter/material.dart';
import 'loading_screen_controller.dart';

/// Global loading screen controller instance
final LoadingScreenController loadingScreenController = LoadingScreenController();

/// Widget that provides the loading screen controller to the widget tree
/// 
/// This widget should be placed at the root of the app to provide
/// access to the loading screen controller throughout the app
class LoadingScreenProvider extends StatefulWidget {
  final Widget child;

  const LoadingScreenProvider({
    super.key,
    required this.child,
  });

  @override
  State<LoadingScreenProvider> createState() => _LoadingScreenProviderState();
}

class _LoadingScreenProviderState extends State<LoadingScreenProvider> {
  @override
  void dispose() {
    // Clean up overlay when widget is disposed
    loadingScreenController.hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
