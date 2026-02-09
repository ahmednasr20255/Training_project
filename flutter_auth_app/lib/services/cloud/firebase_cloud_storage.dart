import 'package:cloud_firestore/cloud_firestore.dart';
import 'cloud_note.dart';
import 'cloud_storage_exceptions.dart';

/// Service class for managing notes in Cloud Firestore
/// 
/// This service provides:
/// - CRUD operations for notes in Firestore
/// - Reactive stream of notes updates
/// - Singleton pattern to prevent multiple instances
/// - User-specific note filtering
class FirebaseCloudStorage {
  // Singleton instance
  static final FirebaseCloudStorage _instance = FirebaseCloudStorage._internal();

  // Factory constructor to get singleton instance
  factory FirebaseCloudStorage() {
    return _instance;
  }

  // Private constructor
  FirebaseCloudStorage._internal();

  /// Collection reference for notes in Firestore
  final notes = FirebaseFirestore.instance.collection('notes');

  /// Create a new note in Firestore
  /// 
  /// Creates a new document in the 'notes' collection with the given ownerUserId
  /// Returns the created CloudNote
  /// Throws CouldNotCreateNoteException if creation fails
  Future<CloudNote> createNewNote({required String ownerUserId}) async {
    try {
      final documentRef = await notes.add({
        'owner_user_id': ownerUserId,
        'text': '',
      });

      final documentSnapshot = await documentRef.get();
      if (!documentSnapshot.exists) {
        throw CouldNotCreateNoteException('Document was not created');
      }

      final data = documentSnapshot.data();
      if (data == null) {
        throw CouldNotCreateNoteException('Document data is null');
      }

      return CloudNote(
        documentId: documentSnapshot.id,
        ownerUserId: data['owner_user_id'] as String,
        text: data['text'] as String,
      );
    } on FirebaseException catch (e) {
      throw CouldNotCreateNoteException('Firebase error: ${e.message}');
    } on CloudStorageException {
      rethrow;
    } catch (e) {
      throw CouldNotCreateNoteException('Unexpected error: $e');
    }
  }

  /// Get all notes for a specific user from Firestore
  /// 
  /// Queries the 'notes' collection for documents where owner_user_id matches
  /// Returns an Iterable of CloudNote objects
  /// Throws CouldNotGetAllNotesException if retrieval fails
  Future<Iterable<CloudNote>> getNotes({required String ownerUserId}) async {
    try {
      final querySnapshot = await notes
          .where('owner_user_id', isEqualTo: ownerUserId)
          .get();

      return querySnapshot.docs.map((doc) {
        return CloudNote.fromSnapshot(doc);
      });
    } on FirebaseException catch (e) {
      throw CouldNotGetAllNotesException('Firebase error: ${e.message}');
    } on CloudStorageException {
      rethrow;
    } catch (e) {
      throw CouldNotGetAllNotesException('Unexpected error: $e');
    }
  }

  /// Update a note's text in Firestore
  /// 
  /// Updates the 'text' field of the document with the given documentId
  /// Throws CouldNotUpdateNoteException if update fails
  Future<void> updateNote({
    required String documentId,
    required String text,
  }) async {
    try {
      await notes.doc(documentId).update({
        'text': text,
      });
    } on FirebaseException catch (e) {
      throw CouldNotUpdateNoteException('Firebase error: ${e.message}');
    } on CloudStorageException {
      rethrow;
    } catch (e) {
      throw CouldNotUpdateNoteException('Unexpected error: $e');
    }
  }

  /// Delete a note from Firestore
  /// 
  /// Deletes the document with the given documentId
  /// Throws CouldNotDeleteNoteException if deletion fails
  Future<void> deleteNote({required String documentId}) async {
    try {
      await notes.doc(documentId).delete();
    } on FirebaseException catch (e) {
      throw CouldNotDeleteNoteException('Firebase error: ${e.message}');
    } on CloudStorageException {
      rethrow;
    } catch (e) {
      throw CouldNotDeleteNoteException('Unexpected error: $e');
    }
  }

  /// Get a reactive stream of all notes for a specific user
  /// 
  /// Returns a Stream that emits Iterable[CloudNote] whenever notes change
  /// The stream filters notes by ownerUserId
  /// Errors in the stream will be emitted as stream errors
  Stream<Iterable<CloudNote>> allNotes({required String ownerUserId}) {
    return notes
        .where('owner_user_id', isEqualTo: ownerUserId)
        .snapshots()
        .map((querySnapshot) {
      return querySnapshot.docs.map((doc) {
        return CloudNote.fromSnapshot(doc);
      });
    }).handleError((error) {
      if (error is FirebaseException) {
        throw CouldNotGetAllNotesException('Firebase error: ${error.message}');
      }
      throw CouldNotGetAllNotesException('Unexpected error: $error');
    });
  }
}
