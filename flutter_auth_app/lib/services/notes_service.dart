import 'dart:async';
import 'database/database_helper.dart';
import '../models/database_user.dart';
import '../models/note.dart';
import 'notes_service_exceptions.dart';
import '../utilities/extensions/list_filter.dart';

/// Service class for managing notes with local caching and reactive streams
/// 
/// This service provides:
/// - Local cache of user-specific notes
/// - Reactive stream of notes updates for current user
/// - CRUD operations that automatically update cache and stream
/// - Singleton pattern to prevent multiple instances
/// - User-specific filtering to prevent cross-user access
class NotesService {
  // Singleton instance
  static final NotesService _instance = NotesService._internal();
  
  // Factory constructor to get singleton instance
  factory NotesService() {
    return _instance;
  }
  
  // Private constructor
  NotesService._internal();
  
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  // Local cache - stores all notes (will be filtered by user)
  // ignore: prefer_final_fields
  List<Note> _notes = [];
  
  // Current user - tracks the logged-in user
  DatabaseUser? _currentUser;
  
  // Stream controller for broadcasting notes updates
  final StreamController<List<Note>> _notesStreamController = 
      StreamController<List<Note>>.broadcast();
  
  /// Getter for current user
  DatabaseUser? get currentUser => _currentUser;
  
  /// Setter for current user
  void setCurrentUser(DatabaseUser user) {
    _currentUser = user;
  }
  
  // Expose user-specific stream getter
  Stream<List<Note>> get allNotes {
    // Throw exception if current user is not set
    if (_currentUser == null) {
      throw UserShouldBeSetBeforeReadingAllNotes(
        'Current user must be set before reading notes. Call setCurrentUser() first.',
      );
    }
    
    // Get current user's notes from cache immediately
    final currentUserNotes = _notes
        .where((note) => note.userId == _currentUser!.id)
        .toList();
    
    // Return stream that starts with current data immediately, then listens for updates
    // Use filter extension to filter notes by currentUser.id
    return Stream.multi((controller) {
      // Send initial data immediately
      controller.add(List.unmodifiable(currentUserNotes));
      
      // Then listen for updates and filter by current user using the filter extension
      final subscription = _notesStreamController.stream
          .filter((note) => note.userId == _currentUser!.id)
          .listen((userNotes) {
            controller.add(List.unmodifiable(userNotes));
          });
      
      // Cancel subscription when stream is closed
      controller.onCancel = () {
        subscription.cancel();
      };
    });
  }
  
  // Track if database is initialized
  bool _isInitialized = false;
  
  /// Clear the current user
  /// This should be called when user logs out
  void clearCurrentUser() {
    _currentUser = null;
    _notes.clear();
    _notesStreamController.add([]);
  }
  
  /// Ensure database is open
  /// 
  /// Safely opens database if not already opened.
  /// This prevents multiple database instances during hot reload.
  Future<void> ensureDbIsOpen() async {
    if (!_isInitialized) {
      // Ensure database is open - this triggers database initialization
      await _dbHelper.database;
      
      _isInitialized = true;
    }
  }
  
  /// Cache notes for a specific user from database
  /// 
  /// Reads notes for the specified user from database, updates _notes, and pushes to stream
  Future<void> _cacheNotesForUser(int userId) async {
    try {
      // Get all notes for this user from database using WHERE user_id = userId
      final userNotes = await _dbHelper.getNotesForUser(userId);
      
      // Update cache - replace notes for this user
      _notes.removeWhere((note) => note.userId == userId);
      _notes.addAll(userNotes);
      _notes.sort((a, b) => a.id.compareTo(b.id));
      
      // Push filtered list to stream (only current user's notes)
      if (_currentUser != null && _currentUser!.id == userId) {
        _notesStreamController.add(List.unmodifiable(
          _notes.where((note) => note.userId == userId).toList()
        ));
      }
    } catch (e) {
      throw Exception('Failed to cache notes: $e');
    }
  }
  
  // ==================== User Operations ====================
  
  /// Get or create a user by email
  /// 
  /// Tries to get existing user, if not found creates a new user
  /// Also sets the current user and caches their notes
  Future<DatabaseUser> getOrCreateUser(String email) async {
    await ensureDbIsOpen();
    // Try to get existing user
    final existingUser = await _dbHelper.getUserByEmail(email);
    if (existingUser != null) {
      // Set current user and cache their notes
      setCurrentUser(existingUser);
      await _cacheNotesForUser(existingUser.id);
      return existingUser;
    }
    
    // Create new user
    final userId = await _dbHelper.insertUser(email);
    final newUser = await _dbHelper.getUserById(userId);
    if (newUser == null) {
      throw Exception('Failed to create user');
    }
    
    // Set current user (new user has no notes yet)
    setCurrentUser(newUser);
    _notesStreamController.add([]);
    
    return newUser;
  }
  
  // ==================== Notes Operations (CRUD) ====================
  
  /// Create a new note
  /// 
  /// Updates cache and stream after creation
  /// Ensures note is linked to the logged-in user
  /// Returns the created note
  Future<Note> createNote({
    required String noteId,
    required int userId,
    required String text,
  }) async {
    await ensureDbIsOpen();
    
    // Prevent cross-user note creation
    if (_currentUser != null && userId != _currentUser!.id) {
      throw Exception('Cannot create note for different user');
    }
    
    final note = Note(
      id: noteId,
      userId: userId,
      text: text,
      isSyncedWithCloud: 0, // Not synced by default
    );
    
    await _dbHelper.createNote(note);
    
    // Update cache
    _notes.add(note);
    _notes.sort((a, b) => a.id.compareTo(b.id));
    
    // Push updated list to stream (only current user's notes)
    if (_currentUser != null && _currentUser!.id == userId) {
      _notesStreamController.add(List.unmodifiable(
        _notes.where((note) => note.userId == _currentUser!.id).toList()
      ));
    }
    
    return note;
  }
  
  /// Get all notes for a specific user
  /// 
  /// Uses WHERE user_id = userId query
  /// Returns notes from database filtered by userId
  Future<List<Note>> getAllNotesForUser(int userId) async {
    await ensureDbIsOpen();
    // Use database query with WHERE user_id = userId
    return await _dbHelper.getNotesForUser(userId);
  }
  
  /// Get a specific note by ID
  /// 
  /// Returns null if note not found
  /// Prevents cross-user note access by validating ownership
  /// Uses WHERE id = noteId AND user_id = currentUserId
  Future<Note?> getNote(String noteId) async {
    await ensureDbIsOpen();
    
    if (_currentUser == null) {
      throw Exception('No user logged in');
    }
    
    // Get note from database with user validation (uses WHERE id = noteId AND user_id = currentUserId)
    final note = await _dbHelper.getNoteByIdForUser(noteId, _currentUser!.id);
    
    if (note == null) {
      return null;
    }
    
    // If found in database but not in cache, update cache
    if (!_notes.any((n) => n.id == noteId)) {
      _notes.add(note);
      _notes.sort((a, b) => a.id.compareTo(b.id));
      
      // Push updated list to stream (only current user's notes)
      _notesStreamController.add(List.unmodifiable(
        _notes.where((note) => note.userId == _currentUser!.id).toList()
      ));
    }
    
    return note;
  }
  
  /// Update a note
  /// 
  /// Updates cache and stream after update
  /// Prevents cross-user note updates by validating ownership
  /// Uses WHERE id = noteId AND user_id = currentUserId
  /// Returns the updated note
  Future<Note> updateNote({
    required String noteId,
    String? text,
    int? isSyncedWithCloud,
  }) async {
    await ensureDbIsOpen();
    
    if (_currentUser == null) {
      throw Exception('No user logged in');
    }
    
    // Get existing note from database with user validation
    final existingNote = await _dbHelper.getNoteByIdForUser(noteId, _currentUser!.id);
    if (existingNote == null) {
      throw Exception('Note not found or access denied');
    }
    
    final updatedNote = existingNote.copyWith(
      text: text,
      isSyncedWithCloud: isSyncedWithCloud,
    );
    
    // Update in database using WHERE id = noteId AND user_id = currentUserId
    // Fix: The updateNoteForUser already uses WHERE clause with noteId
    await _dbHelper.updateNoteForUser(updatedNote, _currentUser!.id);
    
    // Update cache
    final index = _notes.indexWhere((note) => note.id == noteId);
    if (index != -1) {
      _notes[index] = updatedNote;
    } else {
      _notes.add(updatedNote);
      _notes.sort((a, b) => a.id.compareTo(b.id));
    }
    
    // Push updated list to stream (only current user's notes)
    _notesStreamController.add(List.unmodifiable(
      _notes.where((note) => note.userId == _currentUser!.id).toList()
    ));
    
    return updatedNote;
  }
  
  /// Delete a note
  /// 
  /// Updates cache and stream after deletion
  /// Prevents cross-user note deletion by validating ownership
  /// Uses WHERE id = noteId AND user_id = currentUserId
  Future<void> deleteNote(String noteId) async {
    await ensureDbIsOpen();
    
    if (_currentUser == null) {
      throw Exception('No user logged in');
    }
    
    // Get note to verify ownership
    final note = await _dbHelper.getNoteByIdForUser(noteId, _currentUser!.id);
    if (note == null) {
      throw Exception('Note not found or access denied');
    }
    
    // Delete from database using WHERE id = noteId AND user_id = currentUserId
    await _dbHelper.deleteNoteForUser(noteId, _currentUser!.id);
    
    // Update cache
    _notes.removeWhere((note) => note.id == noteId);
    
    // Push updated list to stream (only current user's notes)
    _notesStreamController.add(List.unmodifiable(
      _notes.where((note) => note.userId == _currentUser!.id).toList()
    ));
  }
  
  /// Delete all notes for current user
  /// 
  /// Updates cache and stream after deletion
  Future<void> deleteAllNotes() async {
    await ensureDbIsOpen();
    
    if (_currentUser == null) {
      throw Exception('No user logged in');
    }
    
    // Delete all notes for current user using WHERE user_id = currentUserId
    await _dbHelper.deleteAllNotesForUser(_currentUser!.id);
    
    // Update cache
    _notes.removeWhere((note) => note.userId == _currentUser!.id);
    
    // Push updated list to stream
    _notesStreamController.add([]);
  }
  
  /// Get all notes for a specific user (from cache)
  /// 
  /// Returns notes from cache filtered by userId
  Future<List<Note>> getUserNotes(int userId) async {
    await ensureDbIsOpen();
    return _notes.where((note) => note.userId == userId).toList();
  }
  
  /// Get unsynced notes for a user (for future cloud sync)
  /// Uses WHERE user_id = userId AND is_synced_with_cloud = 0
  Future<List<Note>> getUnsyncedNotes(int userId) async {
    await ensureDbIsOpen();
    return await _dbHelper.getUnsyncedNotes(userId);
  }
  
  /// Mark a note as synced (for future cloud sync)
  /// 
  /// Updates cache and stream after marking as synced
  /// Prevents cross-user operations by validating ownership
  /// Uses WHERE id = noteId AND user_id = currentUserId
  Future<void> markNoteAsSynced(String noteId) async {
    await ensureDbIsOpen();
    
    if (_currentUser == null) {
      throw Exception('No user logged in');
    }
    
    // Get note to verify ownership (uses WHERE id = noteId AND user_id = currentUserId)
    final note = await _dbHelper.getNoteByIdForUser(noteId, _currentUser!.id);
    if (note == null) {
      throw Exception('Note not found or access denied');
    }
    
    await _dbHelper.markNoteAsSynced(noteId);
    
    // Update cache
    final index = _notes.indexWhere((note) => note.id == noteId);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(isSyncedWithCloud: 1);
      
      // Push updated list to stream (only current user's notes)
      _notesStreamController.add(List.unmodifiable(
        _notes.where((note) => note.userId == _currentUser!.id).toList()
      ));
    }
  }
  
  /// Close the database connection
  /// 
  /// Closes the database connection and resets initialization state.
  /// The stream controller remains open to allow continued stream access.
  /// Should be called when the database connection is no longer needed.
  /// Note: In a singleton pattern, this should be used carefully
  /// to avoid closing the database while other parts of the app still need it.
  Future<void> closeDatabase() async {
    await _dbHelper.close();
    _isInitialized = false;
  }
  
  /// Close the service and all resources
  /// 
  /// Closes both the database connection and the stream controller.
  /// Should be called when the service is no longer needed (e.g., app shutdown).
  Future<void> close() async {
    await _notesStreamController.close();
    await _dbHelper.close();
    _isInitialized = false;
    _currentUser = null;
  }
  
  /// Dispose the service and close resources
  /// 
  /// Should be called when the service is no longer needed
  @Deprecated('Use close() instead')
  Future<void> dispose() async {
    await close();
  }
}
