import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../utils/auth_helper.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _userRole;
  String? get userRole => _userRole;

  Future<bool> login(String email, String password) async {
    // Validasi input
    if (email.isEmpty || password.isEmpty) {
      _errorMessage = 'Email dan Password tidak boleh kosong';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _userRole = null;
    notifyListeners();

    try {
      // 1. Login ke Firebase Auth
      await _authService.signIn(email: email.trim(), password: password.trim());

      // 2. CLEAR cache lama dulu, baru fetch role baru
      AuthHelper.clearCache();
      await AuthHelper.initializeUserPermissions();
      _userRole = AuthHelper.getCachedRole();

      // 3. Log untuk debugging
      debugPrint('Login berhasil - Role: $_userRole');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Gagal Login: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
