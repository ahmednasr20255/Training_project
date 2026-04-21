/// Represents a user stored in the local SQLite database
class DatabaseUser {
  /// The unique identifier of the user (primary key, auto-increment)
  final int id;

  /// The user's email address
  final String email;

  /// Creates a DatabaseUser instance
  const DatabaseUser({required this.id, required this.email});

  /// Creates a DatabaseUser from a database row (Map)
  ///
  /// Expects a map with 'id' and 'email' keys
  factory DatabaseUser.fromRow(Map<String, dynamic> row) {
    return DatabaseUser(id: row['id'] as int, email: row['email'] as String);
  }

  /// Converts DatabaseUser to a Map for database operations
  Map<String, dynamic> toMap() {
    return {'id': id, 'email': email};
  }

  @override
  String toString() => 'DatabaseUser(id: $id, email: $email)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || //هل هما نفس الـ object في الذاكرة
      other is DatabaseUser && // من نوع database user
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email;

  @override
  int get hashCode => id.hashCode ^ email.hashCode;
}
