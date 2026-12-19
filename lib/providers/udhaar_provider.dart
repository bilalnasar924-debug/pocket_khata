import 'package:flutter/foundation.dart';
import 'package:pocket_khata/database/database_helper.dart';
import 'package:pocket_khata/models/udhaar_model.dart';

class UdhaarProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<UdhaarModel> _udhaarList = [];
  List<UdhaarModel> get udhaarList => _udhaarList;

  Map<int, int> _remainingAmounts = {};

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Get remaining amount for one Udhaar record.
  int remainingAmountFor(UdhaarModel udhaar) {
    final id = udhaar.id;

    if (id == null) return udhaar.amount;

    return _remainingAmounts[id] ?? udhaar.amount;
  }

  // Total outstanding money lent.
  int get totalOutstandingLent {
    return _udhaarList
        .where((item) => item.type == 'lent')
        .fold<int>(0, (sum, item) => sum + remainingAmountFor(item));
  }

  // Total outstanding money borrowed.
  int get totalOutstandingBorrowed {
    return _udhaarList
        .where((item) => item.type == 'borrowed')
        .fold<int>(0, (sum, item) => sum + remainingAmountFor(item));
  }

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

      // Reload all records, not only the newly added type.
      await _fetchUdhaar();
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
      await _fetchUdhaar();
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

    // Load all remaining balances with one database query.
    _remainingAmounts = await _db.getAllUdhaarRemainingAmounts();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
