
import 'package:flutter/material.dart';
import 'package:pocket_khata/core/constants/app_color.dart';
import 'package:pocket_khata/providers/dashboard_provider.dart';
import 'package:pocket_khata/providers/transaction_provider.dart';
import 'package:pocket_khata/screens/transactions/add_transaction_screen.dart';
import 'package:provider/provider.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _selectedFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final transactions = provider.transactions;

    final filteredTransactions = _selectedFilter == 'all'
        ? transactions
        : transactions
            .where((item) => item.type == _selectedFilter)
            .toList();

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
          Padding(
            padding: const EdgeInsets.all(16),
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

          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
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
                        ? const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 55,
                                  color: AppColors.textSecondary,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'No transactions found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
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

                              return Card(
                                child: ListTile(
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
                                    isIncome ? 'Income' : 'Expense',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    transaction.description?.isNotEmpty == true
                                        ? '${transaction.description}\n${transaction.date}'
                                        : transaction.date,
                                  ),
                                  isThreeLine:
                                      transaction.description?.isNotEmpty == true,
                                  trailing: Text(
                                    '${isIncome ? '+' : '-'}${(transaction.amount / 100).toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: isIncome
                                          ? AppColors.income
                                          : AppColors.expense,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddTransactionScreen(),
            ),
          );

          if (!context.mounted) return;

          await context.read<TransactionProvider>().loadTransactions();
          await context.read<DashboardProvider>().loadDashboard();
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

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
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}