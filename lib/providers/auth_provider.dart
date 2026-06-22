import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  bool _isAdmin = false;
  bool get isAdmin => _isAdmin;

  String? _userName;
  String? get userName => _userName;

  String? _userEmail;
  String? get userEmail => _userEmail;

  String? _userId;
  String? get userId => _userId;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userData = await _authService.login(email, password);
      if (userData == null) {
        _error = 'Usuario no encontrado. Verifique sus credenciales.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final rol = userData['rol'] as String? ?? 'cliente';
      _isAdmin = rol == 'admin';
      _userName = userData['nombre'] as String? ?? 'Usuario';
      _userEmail = userData['correo'] as String? ?? email;
      _userId = userData['id'] as String?;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error de autenticación. Verifique sus credenciales.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _isAdmin = false;
    _userName = null;
    _userEmail = null;
    _userId = null;
    _error = null;
    notifyListeners();
  }
}
