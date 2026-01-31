import 'database_helper.dart';
import '../../models/database_user.dart';
import '../../models/note.dart';

/// Service class that provides a high-level interface for database operations
/// 
/// This service wraps DatabaseHelper and provides convenient methods
/// for common database operations related to users and notes.
class DatabaseService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // ==================== User Operations ====================

  /// Get or create a user by email
  /// 
  /// If the user exists, returns the existing user.
  /// If not, creates a new user and returns it.
  Future<DatabaseUser> getOrCreateUser(String email) async {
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

  // ==================== Notes Operations ====================

  /// Create a new note for a user
  /// 
  /// Returns the created note
  Future<Note> createNote({
    required String noteId,
    required int userId,
    required String text,
  }) async {
    final note = Note(
      id: noteId,
      userId: userId,
      text: text,
      isSyncedWithCloud: 0, // Not synced by default
    );

    await _dbHelper.createNote(note);
    return note;
  }

  /// Get all notes for a user
  Future<List<Note>> getUserNotes(int userId) async {
    return await _dbHelper.getNotesForUser(userId);
  }

  /// Update a note's text
  /// 
  /// Returns the updated note
  Future<Note> updateNoteText({
    required String noteId,
    required String newText,
  }) async {
    final existingNote = await _dbHelper.getNoteById(noteId);
    if (existingNote == null) {
      throw Exception('Note not found');
    }

    final updatedNote = existingNote.copyWith(text: newText);
    await _dbHelper.updateNote(updatedNote);
    return updatedNote;
  }

  /// Delete a note
  Future<void> deleteNote(String noteId) async {
    await _dbHelper.deleteNote(noteId);
  }

  /// Get unsynced notes for a user (for future cloud sync)
  Future<List<Note>> getUnsyncedNotes(int userId) async {
    return await _dbHelper.getUnsyncedNotes(userId);
  }

  /// Mark a note as synced (for future cloud sync)
  Future<void> markNoteAsSynced(String noteId) async {
    await _dbHelper.markNoteAsSynced(noteId);
  }

  /// Close the database connection
  Future<void> close() async {
    await _dbHelper.close();
  }
}
