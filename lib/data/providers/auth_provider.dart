import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {

  final AuthService _authService = AuthService();

  String? role;
  bool isLoading = false;

  get currentUser => _authService.currentUser;

  Future<void> register(
      String name, String email, String password, String role) async {

    try {
      isLoading = true;
      notifyListeners();

      this.role = await _authService.register(
          name, email, password, role);

    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {

    try {
      isLoading = true;
      notifyListeners();

      role = await _authService.login(email, password);

    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    role = null;
    notifyListeners();
  }
}
