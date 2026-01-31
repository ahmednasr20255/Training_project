# SQLite Database Service

This directory contains the SQLite database implementation for the Flutter Auth App.

## Structure

- **database_helper.dart**: Low-level database operations (CRUD)
- **database_service.dart**: High-level service interface for common operations

## Models

- **DatabaseUser**: Represents a user in the database
- **Note**: Represents a note in the database

## Usage Example

```dart
import 'package:flutter_auth_app/services/database/database_service.dart';
import 'package:flutter_auth_app/models/note.dart';
import 'package:uuid/uuid.dart';

// Initialize the service
final dbService = DatabaseService();

// Get or create a user
final user = await dbService.getOrCreateUser('user@example.com');
print('User ID: ${user.id}');

// Create a note
final noteId = const Uuid().v4();
final note = await dbService.createNote(
  noteId: noteId,
  userId: user.id,
  text: 'This is my first note',
);

// Get all notes for a user
final notes = await dbService.getUserNotes(user.id);
print('User has ${notes.length} notes');

// Update a note
final updatedNote = await dbService.updateNoteText(
  noteId: noteId,
  newText: 'Updated note text',
);

// Delete a note
await dbService.deleteNote(noteId);
```

## Database Schema

### Users Table
- `id` (INTEGER PRIMARY KEY AUTOINCREMENT)
- `email` (TEXT NOT NULL UNIQUE)

### Notes Table
- `id` (TEXT PRIMARY KEY)
- `user_id` (INTEGER NOT NULL, FOREIGN KEY)
- `text` (TEXT NOT NULL)
- `is_synced_with_cloud` (INTEGER DEFAULT 0)

## Future Cloud Sync

The `is_synced_with_cloud` field is included to support future cloud synchronization:
- `0` = Not synced
- `1` = Synced

Use `getUnsyncedNotes()` to get notes that need to be synced.
