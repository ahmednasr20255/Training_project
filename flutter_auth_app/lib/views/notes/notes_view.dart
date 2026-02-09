import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:uuid/uuid.dart'; // Commented out - no longer needed for local DB
import '../../services/cloud/firebase_cloud_storage.dart';
import '../../services/cloud/cloud_note.dart';
// import '../../services/notes_service.dart'; // Commented out - migrated to Firebase
// import '../../services/auth/firebase_auth_user.dart'; // Commented out - using Firebase user directly
// import '../../models/note.dart'; // Commented out - migrated to CloudNote
// import '../../models/database_user.dart'; // Commented out - no longer needed
import '../../constants/routes.dart';
import 'notes_list_view.dart';

class NotesView extends StatefulWidget {
  const NotesView({super.key});

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  final FirebaseCloudStorage _cloudStorage = FirebaseCloudStorage();
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  /// Get current Firebase user ID
  String? get _currentUserId {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  Future<void> _addNote() async {
    if (_noteController.text.trim().isEmpty) return;
    
    final userId = _currentUserId;
    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User not logged in'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      // Create new note in Firestore
      final newNote = await _cloudStorage.createNewNote(ownerUserId: userId);
      
      // Update the note with the text
      await _cloudStorage.updateNote(
        documentId: newNote.documentId,
        text: _noteController.text.trim(),
      );
      
      _noteController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note added successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding note: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Handle note deletion
  /// Uses FirebaseCloudStorage.deleteNote() to delete from Firestore
  Future<void> _handleDeleteNote(CloudNote note) async {
    try {
      await _cloudStorage.deleteNote(documentId: note.documentId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note deleted'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting note: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = _currentUserId;
    
    // If user is not logged in, show error
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Your Notes'),
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: const Center(
          child: Text('User not logged in'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Notes'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, Routes.newNoteRoute);
            },
            tooltip: 'New Note',
          ),
        ],
      ),
      body: Column(
        children: [
          // Add Note Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _noteController,
                    decoration: InputDecoration(
                      hintText: 'Write a note...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: 3,
                    onSubmitted: (_) => _addNote(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _addNote,
                  backgroundColor: Colors.blue[600],
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
          ),
          // Notes List - Use StreamBuilder to listen to Firestore stream
          Expanded(
            child: StreamBuilder<Iterable<CloudNote>>(
              stream: _cloudStorage.allNotes(ownerUserId: userId),
              builder: (context, notesSnapshot) {
                // Error state
                if (notesSnapshot.hasError) {
                  final error = notesSnapshot.error.toString();
                  final isPermissionDenied = error.contains('PERMISSION_DENIED') ||
                      error.contains('API has not been used') ||
                      error.contains('it is disabled');
                  
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(
                            isPermissionDenied
                                ? 'Cloud Firestore API غير مفعّل'
                                : 'حدث خطأ في الاتصال',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          if (isPermissionDenied) ...[
                            const Text(
                              'يرجى تفعيل Cloud Firestore API في Firebase Console',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'افتح: Firebase Console → Firestore Database → Create database',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ] else
                            Text(
                              'Error: $error',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12),
                            ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                // Stream will automatically retry
                              });
                            },
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Loading state - show while waiting for first data
                if (notesSnapshot.connectionState == ConnectionState.waiting &&
                    !notesSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Get notes from snapshot (already filtered by ownerUserId in Firestore)
                final notes = notesSnapshot.data ?? <CloudNote>[];
                
                // Filter out empty notes (keep as Iterable, not List)
                final filteredNotes = notes
                    .where((note) => note.text.trim().isNotEmpty);

                // Use NotesListView widget
                return NotesListView(
                  notes: filteredNotes,
                  onDeleteNote: _handleDeleteNote,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
