import 'package:flutter/foundation.dart';
import '../services/dashboard_service.dart';
import '../services/auth_service.dart';
import '../models/dashboard_model.dart';

class DashboardViewModel extends ChangeNotifier {
  final DashboardService _dashboardService = DashboardService();
  final AuthService _authService = AuthService();

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  Stream<DashboardModel> get dashboardStats =>
      _dashboardService.getDashboardStats();

  Future<void> logout() async {
    await _authService.signOut();
  }
}
