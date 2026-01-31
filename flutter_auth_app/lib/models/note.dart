/// Represents a note stored in the local SQLite database
class Note {
  /// The unique identifier of the note (primary key)
  final String id;

  /// The ID of the user who owns this note (foreign key)
  final int userId;

  /// The text content of the note
  final String text;

  /// Whether the note has been synced with the cloud (0 = false, 1 = true)
  final int isSyncedWithCloud;

  /// Creates a Note instance
  const Note({
    required this.id,
    required this.userId,
    required this.text,
    this.isSyncedWithCloud = 0,
  });

  /// Creates a Note from a database row (Map)
  /// 
  /// Expects a map with 'id', 'user_id', 'text', and optionally 'is_synced_with_cloud' keys
  factory Note.fromRow(Map<String, dynamic> row) {
    return Note(
      id: row['id'] as String,
      userId: row['user_id'] as int,
      text: row['text'] as String,
      isSyncedWithCloud: (row['is_synced_with_cloud'] as int?) ?? 0,
    );
  }

  /// Converts Note to a Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'text': text,
      'is_synced_with_cloud': isSyncedWithCloud,
    };
  }

  /// Creates a copy of this note with updated fields
  Note copyWith({
    String? id,
    int? userId,
    String? text,
    int? isSyncedWithCloud,
  }) {
    return Note(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      text: text ?? this.text,
      isSyncedWithCloud: isSyncedWithCloud ?? this.isSyncedWithCloud,
    );
  }

  @override
  String toString() =>
      'Note(id: $id, userId: $userId, text: $text, synced: ${isSyncedWithCloud == 1})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Note &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          text == other.text &&
          isSyncedWithCloud == other.isSyncedWithCloud;

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      text.hashCode ^
      isSyncedWithCloud.hashCode;
}
