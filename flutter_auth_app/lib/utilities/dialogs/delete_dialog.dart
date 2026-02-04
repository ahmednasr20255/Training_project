import 'package:flutter/material.dart';
import 'generic_dialog.dart';

/// Delete confirmation dialog
/// 
/// Returns true when the user confirms delete, false otherwise
Future<bool> showDeleteDialog({
  required BuildContext context,
}) {
  return showGenericDialog<bool>(
    context: context,
    title: 'Delete Note',
    content: 'Are you sure you want to delete this note? This action cannot be undone.',
    options: {
      'Cancel': false,
      'Delete': true,
    },
  ).then((value) => value ?? false);
}
