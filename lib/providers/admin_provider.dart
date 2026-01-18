import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminProvider extends ChangeNotifier {
  bool isAdmin = false;

  // 🔐 BATAS ADMIN (5 ORANG)
  final List<String> adminEmails = [
    'admin1@gmail.com',
    'admin2@gmail.com',
    'admin3@gmail.com',
    'admin4@gmail.com',
    'admin5@gmail.com',
  ];

  void checkAndSetAdmin(User? user) {
    if (user == null) {
      isAdmin = false;
    } else {
      isAdmin = adminEmails.contains(user.email);
    }
    notifyListeners();
  }

  void reset() {
    isAdmin = false;
    notifyListeners();
  }
}
