/// Base exception class for cloud storage operations
abstract class CloudStorageException implements Exception {
  /// The error message
  final String message;

  /// Creates a CloudStorageException with the given message
  const CloudStorageException(this.message);

  @override
  String toString() => 'CloudStorageException: $message';
}

/// Exception thrown when a note could not be created in cloud storage
class CouldNotCreateNoteException extends CloudStorageException {
  /// Creates a CouldNotCreateNoteException with the given message
  const CouldNotCreateNoteException([super.message = 'Could not create note']);

  @override
  String toString() => 'CouldNotCreateNoteException: $message';
}

/// Exception thrown when notes could not be retrieved from cloud storage
class CouldNotGetAllNotesException extends CloudStorageException {
  /// Creates a CouldNotGetAllNotesException with the given message
  const CouldNotGetAllNotesException([super.message = 'Could not get all notes']);

  @override
  String toString() => 'CouldNotGetAllNotesException: $message';
}

/// Exception thrown when a note could not be updated in cloud storage
class CouldNotUpdateNoteException extends CloudStorageException {
  /// Creates a CouldNotUpdateNoteException with the given message
  const CouldNotUpdateNoteException([super.message = 'Could not update note']);

  @override
  String toString() => 'CouldNotUpdateNoteException: $message';
}

/// Exception thrown when a note could not be deleted from cloud storage
class CouldNotDeleteNoteException extends CloudStorageException {
  /// Creates a CouldNotDeleteNoteException with the given message
  const CouldNotDeleteNoteException([super.message = 'Could not delete note']);

  @override
  String toString() => 'CouldNotDeleteNoteException: $message';
}
