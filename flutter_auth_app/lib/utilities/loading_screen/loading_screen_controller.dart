import 'package:flutter/material.dart';

class LoadingScreenController {
  OverlayEntry? _overlayEntry;
  String _currentText = 'Loading...';
  bool _isShowing = false;

  void show(BuildContext context, {String? text}) {
    if (_isShowing) {
      if (text != null && text != _currentText) {
        updateText(context, text);
      }
      return;
    }

    _currentText = text ?? 'Loading...';
    _isShowing = true;

    _overlayEntry = OverlayEntry(
      builder: (context) => _LoadingScreenOverlay(text: _currentText),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void hide() {
    if (!_isShowing || _overlayEntry == null) {
      return;
    }

    _overlayEntry?.remove();
    _overlayEntry = null;
    _isShowing = false;
  }

  void updateText(BuildContext context, String text) {
    if (!_isShowing || _overlayEntry == null) {
      return;
    }

    _currentText = text;
    _overlayEntry?.markNeedsBuild();
  }

  String get currentText => _currentText;
  bool get isShowing => _isShowing;
}

class _LoadingScreenOverlay extends StatefulWidget {
  final String text;

  const _LoadingScreenOverlay({required this.text});

  @override
  State<_LoadingScreenOverlay> createState() => _LoadingScreenOverlayState();
}

class _LoadingScreenOverlayState extends State<_LoadingScreenOverlay> {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 24),
              Text(
                widget.text,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
