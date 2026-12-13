import 'package:flutter/foundation.dart';
import 'package:pocket_khata/database/database_helper.dart';
import 'package:pocket_khata/models/udhaar_model.dart';

class UdhaarProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<UdhaarModel> _udhaarList = [];
  List<UdhaarModel> get udhaarList => _udhaarList;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadUdhaar({String? type}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _fetchUdhaar(type: type);
    } catch (e) {
      _errorMessage = 'Failed to load udhaar list: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addUdhaar(UdhaarModel udhaar) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _db.insertUdhaar(udhaar);
      await _fetchUdhaar(type: udhaar.type);
    } catch (e) {
      _errorMessage = 'Failed to add udhaar: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUdhaar(UdhaarModel udhaar) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _db.updateUdhaar(udhaar);
      await _fetchUdhaar(type: udhaar.type);
    } catch (e) {
      _errorMessage = 'Failed to update udhaar: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchUdhaar({String? type}) async {
    _udhaarList = await _db.getUdhaars(type: type);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
