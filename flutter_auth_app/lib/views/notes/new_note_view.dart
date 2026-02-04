import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../services/notes_service.dart';
import '../../services/auth/firebase_auth_user.dart';
import '../../models/note.dart';

class NewNoteView extends StatefulWidget {
  const NewNoteView({super.key});

  @override
  State<NewNoteView> createState() => _NewNoteViewState();
}

class _NewNoteViewState extends State<NewNoteView> {
  Note? _note;
  late NotesService _notesService;
  late TextEditingController _textController;
  bool _hasReadArguments = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize NotesService
    _notesService = NotesService();
    
    // Initialize TextEditingController
    _textController = TextEditingController();
    
    // Setup text controller listener for auto-save
    _initTextControllerListener();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Read incoming Note argument from ModalRoute settings
    // This must be done in didChangeDependencies, not initState
    if (!_hasReadArguments) {
      final route = ModalRoute.of(context);
      if (route != null) {
        final arguments = route.settings.arguments;
        if (arguments is Note) {
          // If a note is passed, load its text into TextEditingController
          _note = arguments;
          _textController.text = _note!.text;
          // Do not create a new note
        }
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
  /// If note is passed as argument, validates ownership before returning
  /// If no note is passed, creates new note linked to logged-in user
  Future<Note> createNewNote() async {
    // If _note exists (passed as argument), validate ownership
    if (_note != null) {
      // Verify the note belongs to current user by fetching it from database
      // This prevents cross-user note access
      final verifiedNote = await _notesService.getNote(_note!.id);
      if (verifiedNote == null) {
        throw Exception('Note not found or access denied');
      }
      _note = verifiedNote;
      return _note!;
    }

    // If no note is passed, create new note as before
    // Get current authenticated user
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser?.email == null) {
      throw Exception('User not logged in');
    }

    final authUser = FirebaseAuthUser(firebaseUser!);
    
    // Get or create user in database
    final dbUser = await _notesService.getOrCreateUser(authUser.email);
    
    // Create new note using NotesService (linked to logged-in user)
    final noteId = const Uuid().v4();
    final newNote = await _notesService.createNote(
      noteId: noteId,
      userId: dbUser.id,
      text: '', // Start with empty text
    );
    
    // Assign to _note
    _note = newNote;
    
    return _note!;
  }

  /// Delete note if text is empty
  Future<void> deleteNoteIfTextIsEmpty() async {
    if (_textController.text.trim().isEmpty && _note != null) {
      try {
        await _notesService.deleteNote(_note!.id);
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
  /// Ensures editing an existing note updates the database and stream
  Future<void> _saveNoteIfTextNotEmpty() async {
    if (_textController.text.trim().isNotEmpty && _note != null) {
      try {
        // Update note in database - this will automatically update the stream
        await _notesService.updateNote(
          noteId: _note!.id,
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
      ),
      body: FutureBuilder<Note>(
        future: createNewNote(),
        builder: (context, snapshot) {
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error state
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        // Retry by resetting _note (only if it wasn't passed as argument)
                        if (ModalRoute.of(context)?.settings.arguments is! Note) {
                          _note = null;
                        }
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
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
