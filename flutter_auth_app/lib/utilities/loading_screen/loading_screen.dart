import 'package:flutter/material.dart';
import 'loading_screen_controller.dart';

final LoadingScreenController loadingScreenController = LoadingScreenController();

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
    loadingScreenController.hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
