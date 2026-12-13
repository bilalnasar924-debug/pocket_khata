import 'package:flutter/foundation.dart';
import 'package:pocket_khata/database/database_helper.dart';
import 'package:pocket_khata/models/transaction_model.dart';

class TransactionProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadTransactions({String? type, int? categoryId}) async {
    _isLoading = true;
    notifyListeners();
    try {
      _transactions = await _db.getTransactions(
        type: type,
        categoryId: categoryId,
      );
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load transactions: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _db.insertTransaction(transaction);
      await loadTransactions();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to add transaction: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _db.updateTransaction(transaction);
      await loadTransactions();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to update transaction: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _db.deleteTransaction(id);
      await loadTransactions();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to delete transaction: $e';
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
