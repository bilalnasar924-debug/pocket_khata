
import 'package:flutter/material.dart';
import 'package:pocket_khata/core/constants/app_color.dart';
import 'package:pocket_khata/models/transaction_model.dart';
import 'package:pocket_khata/providers/category_provider.dart';
import 'package:pocket_khata/providers/dashboard_provider.dart';
import 'package:pocket_khata/providers/transaction_provider.dart';
import 'package:pocket_khata/screens/transactions/add_transaction_screen.dart';
import 'package:provider/provider.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _selectedFilter = 'all';
  String _selectedDateFilter = 'all';
  String _searchQuery = '';

  DateTimeRange? _customDateRange;

  // Format date as YYYY-MM-DD.
  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Check selected date filter.
  bool _matchesDateFilter(String transactionDate) {
    final date = DateTime.tryParse(transactionDate);

    if (date == null) return false;

    final transactionDay = DateTime(
      date.year,
      date.month,
      date.day,
    );

    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    switch (_selectedDateFilter) {
      case 'today':
        return transactionDay == today;

      case 'week':
        final startOfWeek = today.subtract(
          Duration(days: today.weekday - 1),
        );

        return !transactionDay.isBefore(startOfWeek) &&
            !transactionDay.isAfter(today);

      case 'month':
        final startOfMonth = DateTime(
          now.year,
          now.month,
          1,
        );

        return !transactionDay.isBefore(startOfMonth) &&
            !transactionDay.isAfter(today);

      case 'custom':
        if (_customDateRange == null) return true;

        final startDate = DateTime(
          _customDateRange!.start.year,
          _customDateRange!.start.month,
          _customDateRange!.start.day,
        );

        final endDate = DateTime(
          _customDateRange!.end.year,
          _customDateRange!.end.month,
          _customDateRange!.end.day,
        );

        return !transactionDay.isBefore(startDate) &&
            !transactionDay.isAfter(endDate);

      default:
        return true;
    }
  }

  // Search by category, description, amount, or transaction type.
  bool _matchesSearch(
    TransactionModel transaction,
    String categoryName,
  ) {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) return true;

    final description =
        (transaction.description ?? '').toLowerCase();

    final category = categoryName.toLowerCase();

    final type = transaction.type.toLowerCase();

    final amount = (transaction.amount / 100).toStringAsFixed(2);

    // Also allow searches such as 300 instead of 300.00.
    final amountWithoutDecimals =
        (transaction.amount / 100).toStringAsFixed(0);

    final date = transaction.date.toLowerCase();

    return category.contains(query) ||
        description.contains(query) ||
        type.contains(query) ||
        amount.contains(query) ||
        amountWithoutDecimals.contains(query) ||
        date.contains(query);
  }

  // Open custom date range picker.
  Future<void> _selectCustomDateRange() async {
    final now = DateTime.now();

    final selectedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: _customDateRange,
      helpText: 'Select transaction date range',
      saveText: 'Apply',
    );

    if (selectedRange != null && mounted) {
      setState(() {
        _selectedDateFilter = 'custom';
        _customDateRange = selectedRange;
      });
    }
  }

  // Delete transaction with confirmation.
  Future<void> _deleteTransaction(int id) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: const Text(
          'Are you sure you want to delete this transaction? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;

    try {
      await context.read<TransactionProvider>().deleteTransaction(id);

      if (!mounted) return;

      await context.read<DashboardProvider>().loadDashboard();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaction deleted successfully'),
          backgroundColor: AppColors.income,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete transaction: $e'),
          backgroundColor: AppColors.expense,
        ),
      );
    }
  }

  // Edit transaction.
  Future<void> _editTransaction(
    TransactionModel transaction,
  ) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          transaction: transaction,
        ),
      ),
    );

    if (result == true && mounted) {
      await context.read<TransactionProvider>().loadTransactions();
      await context.read<DashboardProvider>().loadDashboard();
    }
  }

  // Add transaction.
  Future<void> _addTransaction() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTransactionScreen(),
      ),
    );

    if (result == true && mounted) {
      await context.read<TransactionProvider>().loadTransactions();
      await context.read<DashboardProvider>().loadDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    final transactions = provider.transactions;
    final categories = categoryProvider.categories;

    // Apply type, date, and search filters together.
    final filteredTransactions = transactions.where((transaction) {
      final isIncome = transaction.type == 'income';

      final category = categories
          .where((item) => item.id == transaction.categoryId)
          .firstOrNull;

      final categoryName =
          category?.name ?? (isIncome ? 'Income' : 'Expense');

      final matchesType = _selectedFilter == 'all' ||
          transaction.type == _selectedFilter;

      final matchesDate = _matchesDateFilter(transaction.date);

      final matchesSearch = _matchesSearch(
        transaction,
        categoryName,
      );

      return matchesType && matchesDate && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          'Transactions',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),

      body: Column(
        children: [
          // Search field.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search category, description or amount',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.border,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),

          // Income and expense filters.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                _filterButton('All', 'all'),
                const SizedBox(width: 8),
                _filterButton('Income', 'income'),
                const SizedBox(width: 8),
                _filterButton('Expense', 'expense'),
              ],
            ),
          ),

          // Date filters.
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _dateFilterButton('All Dates', 'all'),
                _dateFilterButton('Today', 'today'),
                _dateFilterButton('This Week', 'week'),
                _dateFilterButton('This Month', 'month'),

                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Custom Range'),
                    avatar: const Icon(
                      Icons.calendar_month_outlined,
                      size: 17,
                    ),
                    selected: _selectedDateFilter == 'custom',
                    onSelected: (_) {
                      _selectCustomDateRange();
                    },
                    selectedColor: AppColors.primaryLight,
                    labelStyle: TextStyle(
                      color: _selectedDateFilter == 'custom'
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Selected custom date range.
          if (_selectedDateFilter == 'custom' &&
              _customDateRange != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  const Icon(
                    Icons.date_range,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_formatDate(_customDateRange!.start)}'
                      ' - '
                      '${_formatDate(_customDateRange!.end)}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedDateFilter = 'all';
                        _customDateRange = null;
                      });
                    },
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),

          // Result count.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${filteredTransactions.length} transactions found',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // Transaction list.
          Expanded(
            child: provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : provider.errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(provider.errorMessage!),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                provider.loadTransactions();
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : filteredTransactions.isEmpty
                        ? _buildEmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: filteredTransactions.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final transaction =
                                  filteredTransactions[index];

                              final isIncome =
                                  transaction.type == 'income';

                              final category = categories
                                  .where(
                                    (item) =>
                                        item.id == transaction.categoryId,
                                  )
                                  .firstOrNull;

                              final categoryName = category?.name ??
                                  (isIncome ? 'Income' : 'Expense');

                              return Card(
                                child: ListTile(
                                  onTap: () {
                                    _editTransaction(transaction);
                                  },

                                  leading: CircleAvatar(
                                    backgroundColor: isIncome
                                        ? AppColors.incomeLight
                                        : AppColors.expenseLight,
                                    child: Icon(
                                      isIncome
                                          ? Icons.arrow_downward
                                          : Icons.arrow_upward,
                                      color: isIncome
                                          ? AppColors.income
                                          : AppColors.expense,
                                    ),
                                  ),

                                  title: Text(
                                    categoryName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  subtitle: Text(
                                    transaction.description?.isNotEmpty ==
                                            true
                                        ? '${transaction.description}\n'
                                            '${transaction.date}'
                                        : transaction.date,
                                  ),

                                  isThreeLine:
                                      transaction.description?.isNotEmpty ==
                                          true,

                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${isIncome ? '+' : '-'}'
                                        '${(transaction.amount / 100).toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: isIncome
                                              ? AppColors.income
                                              : AppColors.expense,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            _editTransaction(transaction);
                                          } else if (value == 'delete') {
                                            final id = transaction.id;

                                            if (id != null) {
                                              _deleteTransaction(id);
                                            }
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'edit',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.edit_outlined,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 10),
                                                Text('Edit'),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.delete_outline,
                                                  color: Colors.red,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 10),
                                                Text(
                                                  'Delete',
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addTransaction,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Empty state.
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.search_off,
            size: 55,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          const Text(
            'No transactions found',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try another search or change your filters.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _selectedFilter = 'all';
                _selectedDateFilter = 'all';
                _customDateRange = null;
              });
            },
            child: const Text('Clear all filters'),
          ),
        ],
      ),
    );
  }

  // Income and expense filter.
  Widget _filterButton(String label, String value) {
    final isSelected = _selectedFilter == value;

    return Expanded(
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) {
          setState(() {
            _selectedFilter = value;
          });
        },
        selectedColor: AppColors.primaryLight,
        labelStyle: TextStyle(
          color: isSelected
              ? AppColors.primary
              : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Date filter.
  Widget _dateFilterButton(String label, String value) {
    final isSelected = _selectedDateFilter == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) {
          setState(() {
            _selectedDateFilter = value;
            _customDateRange = null;
          });
        },
        selectedColor: AppColors.primaryLight,
        labelStyle: TextStyle(
          color: isSelected
              ? AppColors.primary
              : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
