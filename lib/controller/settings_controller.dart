import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  RxString pinCode = "".obs;
  StreamSubscription<User?>? _authSub;

  @override
  void onInit() {
    super.onInit();
    fetchSettings();
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        fetchSettings();
      } else {
        pinCode.value = "";
      }
    });
  }

  Future<void> fetchSettings() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final doc = await _db.collection('settings').doc(uid).get();
      final data = doc.data() ?? {};
      pinCode.value = (data['pinCode'] ?? "").toString();
      debugPrint('fetchSettings: uid=$uid pin=${pinCode.value}');
    } catch (e) {
      debugPrint('fetchSettings error: $e');
    }
  }

  Future<void> saveSettings(String pinValue) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await _db.collection('settings').doc(uid).set({
        'userId': uid,
        'pinCode': pinValue,
      }, SetOptions(merge: true));
      pinCode.value = pinValue;
      debugPrint('saveSettings: uid=$uid pin=$pinValue');
    } catch (e) {
      debugPrint('saveSettings error: $e');
    }
  }

  Future<void> resetPin() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await _db.collection('settings').doc(uid).update({
        'pinCode': FieldValue.delete(),
      });
      pinCode.value = "";
      debugPrint('resetPin: uid=$uid');
    } catch (e) {
      try {
        await _db.collection('settings').doc(uid).set({
          'userId': uid,
        }, SetOptions(merge: true));
        pinCode.value = "";
        debugPrint('resetPin fallback: created doc for uid=$uid');
      } catch (err) {
        debugPrint('resetPin error: $err');
      }
    }
  }

  @override
  void onClose() {
    _authSub?.cancel();
    super.onClose();
  }
}
