import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../services/notes_service.dart';
import '../../services/auth/firebase_auth_user.dart';
import '../../models/note.dart';
import '../../models/database_user.dart';
import '../../constants/routes.dart';

class NotesView extends StatefulWidget {
  const NotesView({super.key});

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  final NotesService _notesService = NotesService();
  final TextEditingController _noteController = TextEditingController();
  
  // Future for user creation - initialized in initState
  late Future<DatabaseUser> _userFuture;

  @override
  void initState() {
    super.initState();
    
    // Initialize user future using getOrCreateUser(email)
    // This will also ensure database is open via ensureDbIsOpen() inside getOrCreateUser
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser?.email == null) {
      _userFuture = Future.error('User not logged in');
    } else {
      final authUser = FirebaseAuthUser(firebaseUser!);
      // Open database and get/create user in one future
      _userFuture = _initializeUser(authUser.email);
    }
  }
  
  /// Initialize database and get/create user
  Future<DatabaseUser> _initializeUser(String email) async {
    // Open database in initState
    await _notesService.ensureDbIsOpen();
    
    // Get or create user
    return await _notesService.getOrCreateUser(email);
  }

  @override
  void dispose() {
    // Close database in dispose as per requirements
    // Note: This closes the database connection but keeps the stream controller open.
    // The database will be automatically reopened on next access via ensureDbIsOpen() if needed.
    _notesService.closeDatabase();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _addNote(int userId) async {
    if (_noteController.text.trim().isEmpty) return;

    try {
      final noteId = const Uuid().v4();
      await _notesService.createNote(
        noteId: noteId,
        userId: userId,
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

  @override
  Widget build(BuildContext context) {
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
                    onSubmitted: (_) {
                      // Will be handled by FutureBuilder
                    },
                  ),
                ),
                const SizedBox(width: 8),
                // Button will be enabled in FutureBuilder
                FutureBuilder<DatabaseUser>(
                  future: _userFuture,
                  builder: (context, userSnapshot) {
                    if (userSnapshot.hasData) {
                      return FloatingActionButton(
                        onPressed: () => _addNote(userSnapshot.data!.id),
                        backgroundColor: Colors.blue[600],
                        child: const Icon(Icons.add, color: Colors.white),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
          // Notes List - Use FutureBuilder to wait for user creation
          Expanded(
            child: FutureBuilder<DatabaseUser>(
              future: _userFuture,
              builder: (context, userSnapshot) {
                // Loading state while waiting for user
                if (userSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Error state
                if (userSnapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${userSnapshot.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              final firebaseUser = FirebaseAuth.instance.currentUser;
                              if (firebaseUser?.email != null) {
                                final authUser = FirebaseAuthUser(firebaseUser!);
                                _userFuture = _notesService.getOrCreateUser(authUser.email);
                              }
                            });
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                // User loaded - now use StreamBuilder to listen to allNotes stream
                if (userSnapshot.hasData) {
                  final user = userSnapshot.data!;
                  
                  return StreamBuilder<List<Note>>(
                    stream: _notesService.allNotes,
                    builder: (context, notesSnapshot) {
                      // Error state
                      if (notesSnapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline,
                                  size: 64, color: Colors.red),
                              const SizedBox(height: 16),
                              Text('Error: ${notesSnapshot.error}'),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  // Retry by re-initializing
                                  setState(() {
                                    final firebaseUser = FirebaseAuth.instance.currentUser;
                                    if (firebaseUser?.email != null) {
                                      final authUser = FirebaseAuthUser(firebaseUser!);
                                      _userFuture = _initializeUser(authUser.email);
                                    }
                                  });
                                },
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }

                      // Refactor: Use snapshot.hasData instead of connectionState checks
                      if (notesSnapshot.hasData) {
                        // Get notes from snapshot.data
                        final allNotes = notesSnapshot.data!;
                        
                        // Filter by current user and filter out notes with empty text
                        final userNotes = allNotes
                            .where((note) => note.userId == user.id)
                            .where((note) => note.text.trim().isNotEmpty)
                            .toList();

                        // If filtered list is empty, display "No notes yet" in Center widget
                        if (userNotes.isEmpty) {
                          return const Center(
                            child: Text('No notes yet'),
                          );
                        }

                        // Display notes using ListView.builder
                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: userNotes.length,
                          itemBuilder: (context, index) {
                            final note = userNotes[index];
                            
                            // Each note displayed using ListTile
                            return ListTile(
                              title: Text(
                                note.text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              // Add onTap to navigate to newNoteRoute with note as argument
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  Routes.newNoteRoute,
                                  arguments: note,
                                );
                              },
                            );
                          },
                        );
                      }

                      // Loading state - only show if we don't have data yet
                      return const Center(child: CircularProgressIndicator());
                    },
                  );
                }

                // Fallback (should not reach here)
                return const Center(
                  child: Text('Unexpected state'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
