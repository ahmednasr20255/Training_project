import 'dart:async';
import 'database/database_helper.dart';
import '../models/database_user.dart';
import '../models/note.dart';

/// Service class for managing notes with local caching and reactive streams
/// 
/// This service provides:
/// - Local cache of all notes
/// - Reactive stream of notes updates
/// - CRUD operations that automatically update cache and stream
class NotesService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  // Local cache
  List<Note> _notes = [];
  
  // Stream controller for broadcasting notes updates
  final StreamController<List<Note>> _notesStreamController = 
      StreamController<List<Note>>.broadcast();
  
  // Expose stream getter
  Stream<List<Note>> get allNotes => _notesStreamController.stream;
  
  // Track if database is initialized
  bool _isInitialized = false;
  
  /// Ensure service is initialized
  /// 
  /// Automatically called before operations that require database access
  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;
    
    // Ensure database is open - this triggers database initialization
    await _dbHelper.database;
    
    // Cache all notes from database (called when database opens)
    await _cacheNotes();
    
    _isInitialized = true;
  }
  
  /// Initialize the service and cache notes from database
  /// 
  /// Should be called when the service is first created
  /// This will automatically call _cacheNotes() when database opens
  Future<void> initialize() async {
    await _ensureInitialized();
  }
  
  /// Private method to cache notes from database
  /// 
  /// Reads all notes from database, updates _notes, and pushes to stream
  Future<void> _cacheNotes() async {
    try {
      _notes = await _dbHelper.getAllNotes();
      _notesStreamController.add(List.unmodifiable(_notes));
    } catch (e) {
      throw Exception('Failed to cache notes: $e');
    }
  }
  
  // ==================== User Operations ====================
  
  /// Get or create a user by email
  /// 
  /// Tries to get existing user, if not found creates a new user
  Future<DatabaseUser> getOrCreateUser(String email) async {
    await _ensureInitialized();
    // Try to get existing user
    final existingUser = await _dbHelper.getUserByEmail(email);
    if (existingUser != null) {
      return existingUser;
    }
    
    // Create new user
    final userId = await _dbHelper.insertUser(email);
    final newUser = await _dbHelper.getUserById(userId);
    if (newUser == null) {
      throw Exception('Failed to create user');
    }
    return newUser;
  }
  
  // ==================== Notes Operations (CRUD) ====================
  
  /// Create a new note
  /// 
  /// Updates cache and stream after creation
  /// Returns the created note
  Future<Note> createNote({
    required String noteId,
    required int userId,
    required String text,
  }) async {
    await _ensureInitialized();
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
    
    // Push updated list to stream
    _notesStreamController.add(List.unmodifiable(_notes));
    
    return note;
  }
  
  /// Get a specific note by ID
  /// 
  /// Returns null if note not found
  Future<Note?> getNote(String noteId) async {
    await _ensureInitialized();
    // First check cache
    try {
      final cachedNote = _notes.firstWhere((note) => note.id == noteId);
      return cachedNote;
    } catch (e) {
      // If not in cache, get from database
      final note = await _dbHelper.getNoteById(noteId);
      
      // If found in database but not in cache, update cache
      if (note != null && !_notes.any((n) => n.id == noteId)) {
        _notes.add(note);
        _notes.sort((a, b) => a.id.compareTo(b.id));
        _notesStreamController.add(List.unmodifiable(_notes));
      }
      
      return note;
    }
  }
  
  /// Update a note
  /// 
  /// Updates cache and stream after update
  /// Returns the updated note
  Future<Note> updateNote({
    required String noteId,
    String? text,
    int? isSyncedWithCloud,
  }) async {
    await _ensureInitialized();
    final existingNote = await _dbHelper.getNoteById(noteId);
    if (existingNote == null) {
      throw Exception('Note not found');
    }
    
    final updatedNote = existingNote.copyWith(
      text: text,
      isSyncedWithCloud: isSyncedWithCloud,
    );
    
    await _dbHelper.updateNote(updatedNote);
    
    // Update cache
    final index = _notes.indexWhere((note) => note.id == noteId);
    if (index != -1) {
      _notes[index] = updatedNote;
    } else {
      _notes.add(updatedNote);
      _notes.sort((a, b) => a.id.compareTo(b.id));
    }
    
    // Push updated list to stream
    _notesStreamController.add(List.unmodifiable(_notes));
    
    return updatedNote;
  }
  
  /// Delete a note
  /// 
  /// Updates cache and stream after deletion
  Future<void> deleteNote(String noteId) async {
    await _ensureInitialized();
    await _dbHelper.deleteNote(noteId);
    
    // Update cache
    _notes.removeWhere((note) => note.id == noteId);
    
    // Push updated list to stream
    _notesStreamController.add(List.unmodifiable(_notes));
  }
  
  /// Delete all notes
  /// 
  /// Updates cache and stream after deletion
  Future<void> deleteAllNotes() async {
    await _ensureInitialized();
    await _dbHelper.deleteAllNotes();
    
    // Update cache
    _notes.clear();
    
    // Push updated list to stream
    _notesStreamController.add(List.unmodifiable(_notes));
  }
  
  /// Get all notes for a specific user
  /// 
  /// Returns notes from cache filtered by userId
  Future<List<Note>> getUserNotes(int userId) async {
    return _notes.where((note) => note.userId == userId).toList();
  }
  
  /// Get unsynced notes for a user (for future cloud sync)
  Future<List<Note>> getUnsyncedNotes(int userId) async {
    return await _dbHelper.getUnsyncedNotes(userId);
  }
  
  /// Mark a note as synced (for future cloud sync)
  /// 
  /// Updates cache and stream after marking as synced
  Future<void> markNoteAsSynced(String noteId) async {
    await _ensureInitialized();
    await _dbHelper.markNoteAsSynced(noteId);
    
    // Update cache
    final index = _notes.indexWhere((note) => note.id == noteId);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(isSyncedWithCloud: 1);
      _notesStreamController.add(List.unmodifiable(_notes));
    }
  }
  
  /// Dispose the service and close resources
  /// 
  /// Should be called when the service is no longer needed
  Future<void> dispose() async {
    await _notesStreamController.close();
    await _dbHelper.close();
  }
}
