import 'package:flutter/foundation.dart';
import 'package:pocket_khata/database/database_helper.dart';
import 'package:pocket_khata/models/dashboard_model.dart';

class DashboardProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  DashboardModel? _dashboard;
  bool _isLoading = false;
  String? _errorMessage;

  DashboardModel? get dashboard => _dashboard;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboard = await _db.getDashboardSummary();
    } catch (e) {
      _errorMessage = 'Failed to load dashboard: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
