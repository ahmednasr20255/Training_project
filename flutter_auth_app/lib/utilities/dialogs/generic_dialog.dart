import 'package:flutter/material.dart';

/// Generic dialog utility that supports different return types using generics
/// 
/// This dialog can be used for various purposes by providing custom
/// title, content, and options with their return values.
Future<T?> showGenericDialog<T>({
  required BuildContext context,
  required String title,
  required String content,
  required Map<String, T> options,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: options.entries.map((entry) {
          return TextButton(
            onPressed: () {
              Navigator.of(context).pop(entry.value);
            },
            child: Text(entry.key),
          );
        }).toList(),
      );
    },
  );
}
