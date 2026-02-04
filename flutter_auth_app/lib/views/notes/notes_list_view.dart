import 'package:flutter/material.dart';
import '../../models/note.dart';
import '../../constants/routes.dart';
import '../../utilities/dialogs/delete_dialog.dart';

/// Widget that displays a list of notes
/// 
/// Features:
/// - Displays notes in a ListView
/// - Shows a delete icon
/// - Asks for confirmation before deleting
/// - Calls a callback when delete is confirmed
/// - Navigates to edit note on tap
class NotesListView extends StatelessWidget {
  final List<Note> notes;
  final Function(Note) onDeleteNote;

  const NotesListView({
    super.key,
    required this.notes,
    required this.onDeleteNote,
  });

  @override
  Widget build(BuildContext context) {
    // If filtered list is empty, display "No notes yet" in Center widget
    if (notes.isEmpty) {
      return const Center(
        child: Text('No notes yet'),
      );
    }

    // Display notes using ListView.builder
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        
        // Each note displayed using ListTile
        return ListTile(
          title: Text(
            note.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          // Navigate to edit note on tap
          onTap: () {
            Navigator.pushNamed(
              context,
              Routes.newNoteRoute,
              arguments: note,
            );
          },
          // Show a delete icon
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () async {
              // Ask for confirmation before deleting
              final shouldDelete = await showDeleteDialog(context: context);
              
              // Call callback when delete is confirmed
              if (shouldDelete == true) {
                onDeleteNote(note);
              }
            },
            tooltip: 'Delete note',
          ),
        );
      },
    );
  }
}
