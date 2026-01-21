// lib/controller/notes_controller.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/note_model.dart';

class NotesController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  RxList<Note> notes = <Note>[].obs;
  RxString searchQuery = ''.obs; // لحفظ نص البحث
  String? uid;
  StreamSubscription<QuerySnapshot>? _notesSub;
  StreamSubscription<User?>? _authSub;

  @override
  void onInit() {
    super.onInit();
    uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _listenToNotes();
    }
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      final newUid = user?.uid;
      if (newUid != uid) {
        uid = newUid;
        _notesSub?.cancel();
        notes.clear();
        if (uid != null) {
          _listenToNotes();
        }
      }
      if (uid == null) {
        notes.clear();
      }
    });
  }

  void _listenToNotes() {
    if (uid == null) return;
    _notesSub?.cancel();
    _notesSub = _db
        .collection('notes')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) {
      debugPrint('Notes snapshot received: ${snapshot.docs.length} docs for uid=$uid');
      final list = snapshot.docs.map((doc) {
        final data = doc.data();
        debugPrint(' docId=${doc.id} dataKeys=${data.keys.toList()} userId=${data['userId']} createdAt=${data['createdAt']}');
        return Note(
          id: doc.id,
          title: data['title'] ?? '',
          text: data['body'] ?? data['text'] ?? '',
          createdAt: data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate().toString() : '',
          isHidden: data['isHidden'] ?? false,
        );
      }).toList();
      notes.assignAll(list);
    }, onError: (err) {
      debugPrint('Notes listen error: $err');
    });
  }

  Future<void> addNote(String title, String body, {bool isHidden = false}) async {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUid == null) {
      debugPrint('addNote aborted: no current user');
      return;
    }
    debugPrint('Adding note for uid: $currentUid, title: $title, body length: ${body.length}');
    await _db.collection('notes').add({
      'userId': currentUid,
      'title': title,
      'body': body,
      'isHidden': isHidden,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    debugPrint('Note added for uid: $currentUid');
  }

  /// تحديث مرن للملاحظة: يقبل حقول اختيارية ويعيد true عند النجاح، false عند الفشل.
  Future<bool> updateNote(String noteId, {String? title, String? body, bool? isHidden}) async {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUid == null) {
      debugPrint('updateNote aborted: no current user');
      return false;
    }

    final Map<String, dynamic> payload = {};
    if (title != null) payload['title'] = title;
    if (body != null) payload['body'] = body;
    if (isHidden != null) payload['isHidden'] = isHidden;
    if (payload.isEmpty) {
      debugPrint('updateNote: nothing to update for $noteId');
      return true;
    }
    payload['updatedAt'] = FieldValue.serverTimestamp();

    try {
      await _db.collection('notes').doc(noteId).update(payload);
      debugPrint('Note updated: $noteId by uid: $currentUid');

      // تحديث الذاكرة المحلية فوراً (optimistic local update)
      final idx = notes.indexWhere((n) => n.id == noteId);
      if (idx != -1) {
        final old = notes[idx];
        final updated = Note(
          id: old.id,
          title: title ?? old.title,
          text: body ?? old.text,
          createdAt: old.createdAt,
          isHidden: isHidden ?? old.isHidden,
        );
        notes[idx] = updated;
      }

      return true;
    } catch (e) {
      debugPrint('updateNote error for $noteId: $e');
      return false;
    }
  }

  Future<void> deleteNote(String noteId) async {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUid == null) {
      debugPrint('deleteNote aborted: no current user');
      return;
    }
    try {
      await _db.collection('notes').doc(noteId).delete();
      debugPrint('Note deleted: $noteId by uid: $currentUid');
    } catch (e) {
      debugPrint('deleteNote error for $noteId: $e');
    }
  }

  Note? getNoteById(String id) {
    try {
      return notes.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  /// قائمة الملاحظات المخفية وعددها (مساعدة للواجهات)
  List<Note> get hiddenNotes => notes.where((n) => n.isHidden).toList();
  int get hiddenCount => hiddenNotes.length;

  /// قائمة الملاحظات المفلترة حسب نص البحث
  List<Note> get filteredNotes {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return notes.toList();
    return notes.where((n) {
      final title = n.title.toLowerCase();
      final text = n.text.toLowerCase();
      return title.contains(q) || text.contains(q);
    }).toList();
  }

  @override
  void onClose() {
    _notesSub?.cancel();
    _authSub?.cancel();
    super.onClose();
  }
}
