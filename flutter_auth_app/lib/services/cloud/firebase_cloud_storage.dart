import 'package:cloud_firestore/cloud_firestore.dart';
import 'cloud_note.dart';
import 'cloud_storage_exceptions.dart';

class FirebaseCloudStorage {
  static final FirebaseCloudStorage _instance = FirebaseCloudStorage._internal();

  factory FirebaseCloudStorage() {
    return _instance;
  }

  FirebaseCloudStorage._internal();

  final notes = FirebaseFirestore.instance.collection('notes');

  Future<CloudNote> createNewNote({required String userId}) async {
    try {
      final documentRef = await notes.add({
        'userId': userId,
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
        userId: data['userId'] as String,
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

  Stream<Iterable<CloudNote>> allNotes({required String currentUserId}) {
    return notes
        .where('userId', isEqualTo: currentUserId)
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
