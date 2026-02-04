import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/database_user.dart';
import '../../models/note.dart';

/// Database helper class for managing SQLite database operations
/// 
/// This class handles:
/// - Database initialization and table creation
/// - CRUD operations for Users and Notes
/// - Database versioning and migrations
class DatabaseHelper {
  static const String _databaseName = 'flutter_auth_app.db';
  static const int _databaseVersion = 1;

  // Table names
  static const String _usersTable = 'users';
  static const String _notesTable = 'notes';

  // Users table columns
  static const String _userIdColumn = 'id';
  static const String _userEmailColumn = 'email';

  // Notes table columns
  static const String _noteIdColumn = 'id';
  static const String _noteUserIdColumn = 'user_id';
  static const String _noteTextColumn = 'text';
  static const String _noteSyncedColumn = 'is_synced_with_cloud';

  // Singleton instance
  static DatabaseHelper? _instance;
  static Database? _database;

  DatabaseHelper._internal();

  /// Factory constructor to get singleton instance
  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  /// Get the database instance (lazy initialization)
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDatabase() async {
    // Get the directory for storing the database
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);

    // Open/create the database
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Create database tables
  Future<void> _onCreate(Database db, int version) async {
    // Create Users table
    await db.execute('''
      CREATE TABLE $_usersTable (
        $_userIdColumn INTEGER PRIMARY KEY AUTOINCREMENT,
        $_userEmailColumn TEXT NOT NULL UNIQUE
      )
    ''');

    // Create Notes table
    await db.execute('''
      CREATE TABLE $_notesTable (
        $_noteIdColumn TEXT PRIMARY KEY,
        $_noteUserIdColumn INTEGER NOT NULL,
        $_noteTextColumn TEXT NOT NULL,
        $_noteSyncedColumn INTEGER DEFAULT 0,
        FOREIGN KEY ($_noteUserIdColumn) REFERENCES $_usersTable ($_userIdColumn) ON DELETE CASCADE
      )
    ''');

    // Create index on user_id for faster queries
    await db.execute('''
      CREATE INDEX idx_notes_user_id ON $_notesTable ($_noteUserIdColumn)
    ''');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle future migrations here
    // For now, we'll just recreate tables if version changes
    if (oldVersion < newVersion) {
      await db.execute('DROP TABLE IF EXISTS $_notesTable');
      await db.execute('DROP TABLE IF EXISTS $_usersTable');
      await _onCreate(db, newVersion);
    }
  }

  // ==================== Users Operations ====================

  /// Insert a new user into the database
  /// 
  /// Returns the ID of the inserted user
  Future<int> insertUser(String email) async {
    final db = await database;
    try {
      return await db.insert(
        _usersTable,
        {_userEmailColumn: email},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw Exception('Failed to insert user: $e');
    }
  }

  /// Get a user by email
  /// 
  /// Returns null if user not found
  Future<DatabaseUser?> getUserByEmail(String email) async {
    final db = await database;
    final results = await db.query(
      _usersTable,
      where: '$_userEmailColumn = ?',
      whereArgs: [email],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return DatabaseUser.fromRow(results.first);
  }

  /// Get a user by ID
  /// 
  /// Returns null if user not found
  Future<DatabaseUser?> getUserById(int id) async {
    final db = await database;
    final results = await db.query(
      _usersTable,
      where: '$_userIdColumn = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return DatabaseUser.fromRow(results.first);
  }

  /// Get all users
  Future<List<DatabaseUser>> getAllUsers() async {
    final db = await database;
    final results = await db.query(_usersTable);
    return results.map((row) => DatabaseUser.fromRow(row)).toList();
  }

  /// Delete a user by ID
  /// 
  /// Note: This will cascade delete all notes for this user due to foreign key constraint
  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete(
      _usersTable,
      where: '$_userIdColumn = ?',
      whereArgs: [id],
    );
  }

  // ==================== Notes Operations (CRUD) ====================

  /// Create: Insert a new note for a user
  /// 
  /// Returns the number of rows affected (should be 1 if successful)
  Future<int> createNote(Note note) async {
    final db = await database;
    try {
      return await db.insert(
        _notesTable,
        note.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw Exception('Failed to create note: $e');
    }
  }

  /// Read: Get all notes from the database
  /// 
  /// Returns a list of all notes ordered by id
  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final results = await db.query(
      _notesTable,
      orderBy: '$_noteIdColumn ASC',
    );

    return results.map((row) => Note.fromRow(row)).toList();
  }

  /// Read: Get all notes for a specific user
  /// 
  /// Returns a list of notes ordered by id
  Future<List<Note>> getNotesForUser(int userId) async {
    final db = await database;
    final results = await db.query(
      _notesTable,
      where: '$_noteUserIdColumn = ?',
      whereArgs: [userId],
      orderBy: '$_noteIdColumn ASC',
    );

    return results.map((row) => Note.fromRow(row)).toList();
  }

  /// Read: Get a specific note by ID
  /// 
  /// Returns null if note not found
  Future<Note?> getNoteById(String noteId) async {
    final db = await database;
    final results = await db.query(
      _notesTable,
      where: '$_noteIdColumn = ?',
      whereArgs: [noteId],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return Note.fromRow(results.first);
  }

  /// Read: Get a specific note by ID for a specific user
  /// 
  /// Returns null if note not found or doesn't belong to user
  /// Uses WHERE id = noteId AND user_id = userId
  Future<Note?> getNoteByIdForUser(String noteId, int userId) async {
    final db = await database;
    final results = await db.query(
      _notesTable,
      where: '$_noteIdColumn = ? AND $_noteUserIdColumn = ?',
      whereArgs: [noteId, userId],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return Note.fromRow(results.first);
  }

  /// Update: Modify an existing note
  /// 
  /// Returns the number of rows affected (should be 1 if successful)
  /// Uses WHERE id = noteId (user_id is already in the note object)
  Future<int> updateNote(Note note) async {
    final db = await database;
    try {
      return await db.update(
        _notesTable,
        note.toMap(),
        where: '$_noteIdColumn = ?',
        whereArgs: [note.id],
      );
    } catch (e) {
      throw Exception('Failed to update note: $e');
    }
  }

  /// Update: Modify an existing note for a specific user
  /// 
  /// Returns the number of rows affected (should be 1 if successful)
  /// Uses WHERE id = noteId AND user_id = userId to prevent cross-user updates
  Future<int> updateNoteForUser(Note note, int userId) async {
    final db = await database;
    try {
      return await db.update(
        _notesTable,
        note.toMap(),
        where: '$_noteIdColumn = ? AND $_noteUserIdColumn = ?',
        whereArgs: [note.id, userId],
      );
    } catch (e) {
      throw Exception('Failed to update note: $e');
    }
  }

  /// Delete: Remove a note by ID
  /// 
  /// Returns the number of rows affected (should be 1 if successful)
  /// Uses WHERE id = noteId
  Future<int> deleteNote(String noteId) async {
    final db = await database;
    try {
      return await db.delete(
        _notesTable,
        where: '$_noteIdColumn = ?',
        whereArgs: [noteId],
      );
    } catch (e) {
      throw Exception('Failed to delete note: $e');
    }
  }

  /// Delete: Remove a note by ID for a specific user
  /// 
  /// Returns the number of rows affected (should be 1 if successful)
  /// Uses WHERE id = noteId AND user_id = userId to prevent cross-user deletion
  Future<int> deleteNoteForUser(String noteId, int userId) async {
    final db = await database;
    try {
      return await db.delete(
        _notesTable,
        where: '$_noteIdColumn = ? AND $_noteUserIdColumn = ?',
        whereArgs: [noteId, userId],
      );
    } catch (e) {
      throw Exception('Failed to delete note: $e');
    }
  }

  /// Delete all notes from the database
  /// 
  /// Returns the number of rows deleted
  Future<int> deleteAllNotes() async {
    final db = await database;
    try {
      return await db.delete(_notesTable);
    } catch (e) {
      throw Exception('Failed to delete all notes: $e');
    }
  }

  /// Delete all notes for a specific user
  /// 
  /// Returns the number of rows deleted
  Future<int> deleteAllNotesForUser(int userId) async {
    final db = await database;
    try {
      return await db.delete(
        _notesTable,
        where: '$_noteUserIdColumn = ?',
        whereArgs: [userId],
      );
    } catch (e) {
      throw Exception('Failed to delete notes for user: $e');
    }
  }

  /// Get notes that are not synced with cloud
  /// 
  /// Useful for future cloud sync implementation
  Future<List<Note>> getUnsyncedNotes(int userId) async {
    final db = await database;
    final results = await db.query(
      _notesTable,
      where: '$_noteUserIdColumn = ? AND $_noteSyncedColumn = ?',
      whereArgs: [userId, 0],
      orderBy: '$_noteIdColumn ASC',
    );

    return results.map((row) => Note.fromRow(row)).toList();
  }

  /// Mark a note as synced with cloud
  /// 
  /// Useful for future cloud sync implementation
  Future<int> markNoteAsSynced(String noteId) async {
    final db = await database;
    return await db.update(
      _notesTable,
      {_noteSyncedColumn: 1},
      where: '$_noteIdColumn = ?',
      whereArgs: [noteId],
    );
  }

  /// Close the database connection
  /// 
  /// Should be called when the app is closing
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
