import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a note stored in Cloud Firestore
class CloudNote {
  /// The document ID in Firestore (unique identifier)
  final String documentId;

  /// The user ID of the note owner
  final String ownerUserId;

  /// The text content of the note
  final String text;

  /// Creates a CloudNote instance
  const CloudNote({
    required this.documentId,
    required this.ownerUserId,
    required this.text,
  });

  /// Creates a CloudNote from a Firestore QueryDocumentSnapshot
  /// 
  /// Expects a QueryDocumentSnapshot[Map[String, dynamic]] from Firestore
  factory CloudNote.fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return CloudNote(
      documentId: snapshot.id,
      ownerUserId: data['owner_user_id'] as String,
      text: data['text'] as String,
    );
  }

  /// Converts CloudNote to a Map for Firestore operations
  Map<String, dynamic> toMap() {
    return {
      'owner_user_id': ownerUserId,
      'text': text,
    };
  }

  /// Creates a copy of this note with updated fields
  CloudNote copyWith({
    String? documentId,
    String? ownerUserId,
    String? text,
  }) {
    return CloudNote(
      documentId: documentId ?? this.documentId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      text: text ?? this.text,
    );
  }

  @override
  String toString() =>
      'CloudNote(documentId: $documentId, ownerUserId: $ownerUserId, text: $text)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CloudNote &&
          runtimeType == other.runtimeType &&
          documentId == other.documentId &&
          ownerUserId == other.ownerUserId &&
          text == other.text;

  @override
  int get hashCode =>
      documentId.hashCode ^ ownerUserId.hashCode ^ text.hashCode;
}
