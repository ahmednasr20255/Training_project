import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/database_user.dart';
import '../../models/note.dart';

class DatabaseHelper {
  static const String _databaseName = 'flutter_auth_app.db';
  static const int _databaseVersion = 1;

  static const String _usersTable = 'users';
  static const String _notesTable = 'notes';
  static const String _userIdColumn = 'id';
  static const String _userEmailColumn = 'email';
  static const String _noteIdColumn = 'id';
  static const String _noteUserIdColumn = 'user_id';
  static const String _noteTextColumn = 'text';
  static const String _noteSyncedColumn = 'is_synced_with_cloud';
  static DatabaseHelper? _instance;
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_usersTable (
        $_userIdColumn INTEGER PRIMARY KEY AUTOINCREMENT,
        $_userEmailColumn TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE $_notesTable (
        $_noteIdColumn TEXT PRIMARY KEY,
        $_noteUserIdColumn INTEGER NOT NULL,
        $_noteTextColumn TEXT NOT NULL,
        $_noteSyncedColumn INTEGER DEFAULT 0,
        FOREIGN KEY ($_noteUserIdColumn) REFERENCES $_usersTable ($_userIdColumn) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_notes_user_id ON $_notesTable ($_noteUserIdColumn)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      await db.execute('DROP TABLE IF EXISTS $_notesTable');
      await db.execute('DROP TABLE IF EXISTS $_usersTable');
      await _onCreate(db, newVersion);
    }
  }

  // ==================== Users Operations ====================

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

  Future<List<DatabaseUser>> getAllUsers() async {
    final db = await database;
    final results = await db.query(_usersTable);
    return results.map((row) => DatabaseUser.fromRow(row)).toList();
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete(
      _usersTable,
      where: '$_userIdColumn = ?',
      whereArgs: [id],
    );
  }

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

  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final results = await db.query(
      _notesTable,
      orderBy: '$_noteIdColumn ASC',
    );

    return results.map((row) => Note.fromRow(row)).toList();
  }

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

  Future<int> deleteAllNotes() async {
    final db = await database;
    try {
      return await db.delete(_notesTable);
    } catch (e) {
      throw Exception('Failed to delete all notes: $e');
    }
  }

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

  Future<int> markNoteAsSynced(String noteId) async {
    final db = await database;
    return await db.update(
      _notesTable,
      {_noteSyncedColumn: 1},
      where: '$_noteIdColumn = ?',
      whereArgs: [noteId],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
