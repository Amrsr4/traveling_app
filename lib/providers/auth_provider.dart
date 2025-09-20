import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;

  void login(String email, String password) {
    if (password == "123456") {
      _isLoggedIn = true;
      notifyListeners();
    } else {
      throw Exception("Invalid password. Try again.");
    }
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }
}
