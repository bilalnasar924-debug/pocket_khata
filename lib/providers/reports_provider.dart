import 'package:flutter/foundation.dart';
import 'package:pocket_khata/database/database_helper.dart';

class ReportsProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  DateTime _selectedMonth = DateTime.now();

  DateTime get selectedMonth => _selectedMonth;

  int _totalIncome = 0;
  int get totalIncome => _totalIncome;

  int _totalExpenses = 0;
  int get totalExpenses => _totalExpenses;

  int _monthlySavings = 0;
  int get monthlySavings => _monthlySavings;

  List<Map<String, dynamic>> _expenseCategories = [];
  List<Map<String, dynamic>> get expenseCategories => _expenseCategories;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadReport({DateTime? month}) async {
    if (month != null) {
      _selectedMonth = DateTime(month.year, month.month);
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _db.getMonthlyReport(_selectedMonth);

      _totalIncome = result['income'] as int;
      _totalExpenses = result['expenses'] as int;
      _monthlySavings = result['savings'] as int;

      _expenseCategories = List<Map<String, dynamic>>.from(
        result['expenseCategories'] as List,
      );
    } catch (e) {
      _errorMessage = 'Failed to load monthly report: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> previousMonth() async {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);

    await loadReport();
  }

  Future<void> nextMonth() async {
    final currentMonth = DateTime.now();

    if (_selectedMonth.year == currentMonth.year &&
        _selectedMonth.month == currentMonth.month) {
      return;
    }

    final next = DateTime(_selectedMonth.year, _selectedMonth.month + 1);

    if (next.isAfter(DateTime(currentMonth.year, currentMonth.month))) {
      return;
    }

    _selectedMonth = next;
    await loadReport();
  }

  bool get canGoNext {
    final currentMonth = DateTime.now();

    return _selectedMonth.year != currentMonth.year ||
        _selectedMonth.month != currentMonth.month;
  }

  Future<void> refresh() async {
    await loadReport();
  }
}
