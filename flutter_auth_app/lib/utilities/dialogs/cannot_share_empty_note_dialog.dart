import 'package:flutter/material.dart';
import 'generic_dialog.dart';

/// Dialog that informs the user that empty notes cannot be shared
/// 
/// Uses the existing generic dialog pattern
Future<void> showCannotShareEmptyNoteDialog({
  required BuildContext context,
}) {
  return showGenericDialog<void>(
    context: context,
    title: 'Cannot Share Note',
    content: 'Empty notes cannot be shared. Please add some text to your note before sharing.',
    options: {
      'OK': null,
    },
  ).then((_) => null);
}
