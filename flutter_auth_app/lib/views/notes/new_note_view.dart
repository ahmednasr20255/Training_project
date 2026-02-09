import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
// import 'package:uuid/uuid.dart'; // Commented out - no longer needed for local DB
import '../../services/cloud/firebase_cloud_storage.dart';
// import '../../services/notes_service.dart'; // Commented out - migrated to Firebase
// import '../../services/auth/firebase_auth_user.dart'; // Commented out - using Firebase user directly
import '../../services/cloud/cloud_note.dart';
// import '../../models/note.dart'; // Commented out - migrated to CloudNote
import '../../utilities/dialogs/cannot_share_empty_note_dialog.dart';

class NewNoteView extends StatefulWidget {
  const NewNoteView({super.key});

  @override
  State<NewNoteView> createState() => _NewNoteViewState();
}

class _NewNoteViewState extends State<NewNoteView> {
  CloudNote? _note;
  final FirebaseCloudStorage _cloudStorage = FirebaseCloudStorage();
  late TextEditingController _textController;
  bool _hasReadArguments = false;
  Future<CloudNote>? _noteFuture;

  @override
  void initState() {
    super.initState();
    
    // Initialize TextEditingController
    _textController = TextEditingController();
    
    // Setup text controller listener for auto-save
    _initTextControllerListener();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Read incoming CloudNote argument from ModalRoute settings
    // This must be done in didChangeDependencies, not initState
    if (!_hasReadArguments) {
      final route = ModalRoute.of(context);
      if (route != null) {
        final arguments = route.settings.arguments;
        if (arguments is CloudNote) {
          // If a note is passed, load its text into TextEditingController
          _note = arguments;
          _textController.text = _note!.text;
          // Set future to return the existing note immediately
          _noteFuture = Future.value(_note!);
        } else {
          // No note passed, create a new one
          _noteFuture = createOrGetExistingNote();
        }
      } else {
        // No route, create a new note
        _noteFuture = createOrGetExistingNote();
      }
      _hasReadArguments = true;
    }
  }

  /// Setup text controller listener to auto-save on text change
  void _setupTextControllerListener() {
    // Auto-save when text changes
    if (_note != null && _textController.text.trim().isNotEmpty) {
      _saveNoteIfTextNotEmpty();
    }
  }
  
  /// Initialize text controller listener
  void _initTextControllerListener() {
    _textController.addListener(_setupTextControllerListener);
  }

  /// Create a new note or return existing note
  /// 
  /// If note is passed as argument, returns it directly (ownership validated by Firestore)
  /// If no note is passed, creates new note linked to logged-in Firebase user
  Future<CloudNote> createOrGetExistingNote() async {
    // If _note exists (passed as argument), return it
    // Firestore security rules will handle ownership validation
    if (_note != null) {
      return _note!;
    }

    // If no note is passed, create new note
    // Get current authenticated Firebase user
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      throw Exception('User not logged in');
    }

    // Use Firebase user ID directly (no local user creation needed)
    final ownerUserId = firebaseUser.uid;
    
    // Create new note using FirebaseCloudStorage
    final newNote = await _cloudStorage.createNewNote(ownerUserId: ownerUserId);
    
    // Assign to _note
    _note = newNote;
    
    return _note!;
  }

  /// Delete note if text is empty
  Future<void> deleteNoteIfTextIsEmpty() async {
    if (_textController.text.trim().isEmpty && _note != null) {
      try {
        await _cloudStorage.deleteNote(documentId: _note!.documentId);
        _note = null;
      } catch (e) {
        // Handle error silently or show snackbar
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
  }

  /// Save note if text is not empty
  /// Ensures editing an existing note updates Firestore
  Future<void> _saveNoteIfTextNotEmpty() async {
    if (_textController.text.trim().isNotEmpty && _note != null) {
      try {
        // Update note in Firestore
        await _cloudStorage.updateNote(
          documentId: _note!.documentId,
          text: _textController.text.trim(),
        );
      } catch (e) {
        // Handle error silently or show snackbar
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error saving note: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  /// Share the current note
  /// 
  /// Checks if note exists and has text before sharing
  /// Shows dialog if note is empty
  Future<void> _shareNote() async {
    // Check if note exists and has text
    if (_note == null || _textController.text.trim().isEmpty) {
      // Show dialog informing user that empty notes cannot be shared
      await showCannotShareEmptyNoteDialog(context: context);
      return;
    }

    // Share the note text
    await Share.share(_textController.text.trim());
  }

  @override
  void dispose() {
    // Remove listener before disposing
    _textController.removeListener(_setupTextControllerListener);
    
    // Call deleteNoteIfTextIsEmpty() - fire and forget
    deleteNoteIfTextIsEmpty();
    
    // Call saveNoteIfTextNotEmpty() - fire and forget
    _saveNoteIfTextNotEmpty();
    
    // Dispose controller
    _textController.dispose();
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Note'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareNote,
            tooltip: 'Share note',
          ),
        ],
      ),
      body: FutureBuilder<CloudNote>(
        future: _noteFuture ?? Future.error('Note future not initialized'),
        builder: (context, snapshot) {
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error state
          if (snapshot.hasError) {
            final error = snapshot.error.toString();
            final isPermissionDenied = error.contains('PERMISSION_DENIED') ||
                error.contains('API has not been used') ||
                error.contains('it is disabled');
            
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      isPermissionDenied
                          ? 'Cloud Firestore API غير مفعّل'
                          : 'حدث خطأ في إنشاء الملاحظة',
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
                          // Retry by resetting _note (only if it wasn't passed as argument)
                          if (ModalRoute.of(context)?.settings.arguments is! CloudNote) {
                            _note = null;
                            _hasReadArguments = false;
                            _noteFuture = createOrGetExistingNote();
                          }
                        });
                      },
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Note created/loaded successfully
          if (snapshot.hasData) {
            // Display TextField
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _textController,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  hintText: 'Start typing your notes',
                  border: InputBorder.none,
                ),
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
            );
          }

          // Fallback
          return const Center(
            child: Text('Unexpected state'),
          );
        },
      ),
    );
  }
}
