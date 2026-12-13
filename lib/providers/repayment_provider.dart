import 'package:flutter/foundation.dart';
import 'package:pocket_khata/database/database_helper.dart';
import 'package:pocket_khata/models/repayment_model.dart';

class RepaymentProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  bool _isLoading = false;
  String? _errorMessage;
  int _totalRepaid = 0;
  int _remainingAmount = 0;
  int get totalRepaid => _totalRepaid;
  int get remainingAmount => _remainingAmount;
  List<RepaymentModel> _repayments = [];
  List<RepaymentModel> get repayments => _repayments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Future<void> addRepayment(RepaymentModel repayment) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _db.addRepayment(repayment);
      await _fetchRepaymentDetails(repayment.udhaarId);
    } catch (e) {
      _errorMessage = 'Failed to add repayment: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRepaymentDetails(int udhaarId) async {
    _isLoading = true;
    _errorMessage = null;
    _repayments = [];
    _totalRepaid = 0;
    _remainingAmount = 0;

    notifyListeners();

    try {
      await _fetchRepaymentDetails(udhaarId);
    } catch (e) {
      _errorMessage = 'Failed to fetch repayment details: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchRepaymentDetails(int udhaarId) async {
    _repayments = await _db.getRepaymentsByUdhaarId(udhaarId);
    _totalRepaid = await _db.getTotalRepayments(udhaarId);
    _remainingAmount = await _db.getRemainingUdhaar(udhaarId);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
