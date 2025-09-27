import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  // String? _token;
  String? _sendername;
  int? _id;

  // String? get token => _token;
  String? get sendername => _sendername;
  int? get id => _id;

  // bool get isLoggedIn => _token != null;

  void login(String sendername, int id) {
    // _token = token;
    _sendername = sendername;
    _id = id;
    notifyListeners();
  }

  void logout() {
    _sendername = null;
    _id = null;
    notifyListeners();
  }
}
