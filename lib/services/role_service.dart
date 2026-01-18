// services/role_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class RoleService extends ChangeNotifier {
  RoleService._private();
  static final RoleService instance = RoleService._private();

  String? _role;
  String? get role => _role;
  bool get isAdmin => _role == 'admin';
  bool get isDokter => _role == 'dokter';
  bool get isOwner => _role == 'owner';

  Future<void> loadRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _role = null;
      notifyListeners();
      return;
    }
    final snap = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    _role = snap.exists ? (snap.data()?['role'] as String?) : null;
    notifyListeners();
  }

  // Optional: helper untuk reload
  Future<void> refresh() async => await loadRole();
}
