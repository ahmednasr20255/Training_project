import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/cloud/firebase_cloud_storage.dart';
import '../../services/cloud/cloud_note.dart';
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
    _textController = TextEditingController();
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

  void _setupTextControllerListener() {
    if (_note != null && _textController.text.trim().isNotEmpty) {
      _saveNoteIfTextNotEmpty();
    }
  }
  
  void _initTextControllerListener() {
    _textController.addListener(_setupTextControllerListener);
  }

  Future<CloudNote> createOrGetExistingNote() async {
    if (_note != null) {
      return _note!;
    }

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      throw Exception('User not logged in');
    }

    final ownerUserId = firebaseUser.uid;
    final newNote = await _cloudStorage.createNewNote(ownerUserId: ownerUserId);
    _note = newNote;
    return _note!;
  }

  Future<void> deleteNoteIfTextIsEmpty() async {
    if (_textController.text.trim().isEmpty && _note != null) {
      try {
        await _cloudStorage.deleteNote(documentId: _note!.documentId);
        _note = null;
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
  }

  Future<void> _saveNoteIfTextNotEmpty() async {
    if (_textController.text.trim().isNotEmpty && _note != null) {
      try {
        await _cloudStorage.updateNote(
          documentId: _note!.documentId,
          text: _textController.text.trim(),
        );
      } catch (e) {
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

  Future<void> _shareNote() async {
    if (_note == null || _textController.text.trim().isEmpty) {
      await showCannotShareEmptyNoteDialog(context: context);
      return;
    }
    await Share.share(_textController.text.trim());
  }

  @override
  void dispose() {
    _textController.removeListener(_setupTextControllerListener);
    deleteNoteIfTextIsEmpty();
    _saveNoteIfTextNotEmpty();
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
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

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

          if (snapshot.hasData) {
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

          return const Center(
            child: Text('Unexpected state'),
          );
        },
      ),
    );
  }
}
