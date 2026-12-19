import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/note.dart';

/// Cloud Firestore notes storage.
/// Notes live in users/{uid}/notes so every user only sees their own notes,
/// and snapshots() gives real-time updates automatically.
class NotesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _notes =>
      _db.collection('users').doc(_uid).collection('notes');

  /// Real-time stream of the current user's notes, newest first.
  Stream<List<Note>> watchNotes() {
    return _notes.orderBy('updatedAt', descending: true).snapshots().map(
          (snapshot) => snapshot.docs.map(Note.fromFirestore).toList(),
        );
  }

  Future<String> addNote(Note note) async {
    final doc = await _notes.add(note.toMap(isNew: true));
    return doc.id;
  }

  Future<void> updateNote(Note note) async {
    await _notes.doc(note.id).update(note.toMap());
  }

  Future<void> deleteNote(String noteId) async {
    await _notes.doc(noteId).delete();
  }

  Future<void> togglePin(Note note) async {
    await _notes.doc(note.id).update({
      'isPinned': !note.isPinned,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Bonus: upload an image for a note to Firebase Storage and
  /// return its download URL. Returns null if storage is not enabled.
  Future<String?> uploadNoteImage(String noteId, File imageFile) async {
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('notes')
          .child(_uid)
          .child('$noteId.jpg');
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (_) {
      return null;
    }
  }
}
