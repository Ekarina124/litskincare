// lib/providers/store_profile_provider.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StoreProfileProvider extends ChangeNotifier {
  String _id = "";
  String _name = "";
  String _email = "";
  String _phone = "";
  String _address = "";
  String _photoUrl = "";

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  String get id => _id;
  String get name => _name;
  String get email => _email;
  String get phone => _phone;
  String get address => _address;
  String get photoUrl => _photoUrl;

  bool get isEmpty => _name.isEmpty && _email.isEmpty && _photoUrl.isEmpty;

  void updateStoreProfile({
    String? name,
    String? email,
    String? phone,
    String? address,
  }) {
    if (name != null) _name = name;
    if (email != null) _email = email;
    if (phone != null) _phone = phone;
    if (address != null) _address = address;
    notifyListeners();
  }

  Future<bool> saveToFirestore() async {
    try {
      final data = {
        'name': _name,
        'email': _email,
        'phone': _phone,
        'address': _address,
        'photoUrl': _photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (_id.isEmpty) {
        final uid = FirebaseAuth.instance.currentUser!.uid;

        final docRef = _firestore.collection('store_profiles').doc(uid);

        await docRef.set(data);
        _id = uid;

        // simpan storeId ke local
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('storeId', _id);
      } else {
        await _firestore
            .collection('store_profiles')
            .doc(_id)
            .set(data, SetOptions(merge: true));
      }

      /*if (_id.isEmpty) {
        final doc = await _firestore.collection('store_profiles').add(data);
        _id = doc.id;
      } else {
        await _firestore
            .collection('store_profiles')
            .doc(_id)
            .set(data, SetOptions(merge: true));
      }*/

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('saveToFirestore error: $e');
      return false;
    }
  }

  Future<String?> uploadPhoto(File file) async {
    try {
      if (_id.isEmpty) {
        throw Exception('Store belum disimpan. Simpan toko terlebih dahulu.');
      }

      final ref = _storage.ref().child('store_photos').child('$_id.jpg');
      final uploadTask = ref.putFile(file);
      final taskSnap = await uploadTask.whenComplete(() {});
      final url = await taskSnap.ref.getDownloadURL();

      _photoUrl = url;

      await _firestore.collection('store_profiles').doc(_id).set({
        'photoUrl': _photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      notifyListeners();
      return url;
    } catch (e) {
      debugPrint('uploadPhoto error: $e');
      return null;
    }
  }

  Future<void> loadFromFirestoreByStoreId(String storeDocId) async {
    try {
      final doc = await _firestore
          .collection('store_profiles')
          .doc(storeDocId)
          .get();
      if (!doc.exists) return;
      final data = doc.data()!;
      _id = doc.id;
      _name = (data['name'] ?? '') as String;
      _email = (data['email'] ?? '') as String;
      _phone = (data['phone'] ?? '') as String;
      _address = (data['address'] ?? '') as String;
      _photoUrl = (data['photoUrl'] ?? '') as String;
      notifyListeners();
    } catch (e) {
      debugPrint('loadFromFirestoreByStoreId error: $e');
    }
  }

  /// ================== NEW: persistence + owner flag helpers ==================

  /// Load store id from SharedPreferences if exists, then load store data.
  Future<void> loadFromPrefsIfExists() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sId = prefs.getString('storeId') ?? '';
      if (sId.isNotEmpty) {
        await loadFromFirestoreByStoreId(sId);
      }
    } catch (e) {
      debugPrint('loadFromPrefsIfExists error: $e');
    }
  }

  /// After saving store profile (and store id exists), mark current user doc as owner.
  Future<void> markCurrentUserAsOwner() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null || _id.isEmpty) return;

      await _firestore.collection('users').doc(uid).set({
        'isOwner': true,
        'storeId': _id,
        'ownerSince': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // persist locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('storeId', _id);
    } catch (e) {
      debugPrint('markCurrentUserAsOwner error: $e');
    }
  }

  /// Optional: helper to clear stored owner flag and local store info
  Future<void> unmarkCurrentUserAsOwner() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await _firestore.collection('users').doc(uid).set({
          'isOwner': false,
          'storeId': FieldValue.delete(),
        }, SetOptions(merge: true));
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('storeId');

      // reset provider store fields
      _id = "";
      _name = "";
      _email = "";
      _phone = "";
      _address = "";
      _photoUrl = "";
      notifyListeners();
    } catch (e) {
      debugPrint('unmarkCurrentUserAsOwner error: $e');
    }
  }
}
