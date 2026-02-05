/// Exception thrown when trying to read notes before setting current user
class UserShouldBeSetBeforeReadingAllNotes implements Exception {
  final String message;

  UserShouldBeSetBeforeReadingAllNotes(this.message);

  @override
  String toString() => 'UserShouldBeSetBeforeReadingAllNotes: $message';
}
