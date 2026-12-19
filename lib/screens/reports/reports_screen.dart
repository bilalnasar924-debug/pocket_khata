import 'package:flutter/material.dart';
import 'package:pocket_khata/providers/reports_provider.dart';
import 'package:pocket_khata/providers/settings_provider.dart';
import 'package:provider/provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReportsProvider>().loadReport();
    });
  }

  String _formatAmount(int amount) {
    return (amount / 100).toStringAsFixed(2);
  }

  String _formatMonth(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final currency =
        context.watch<SettingsProvider>().settings?.currency ?? 'PKR';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Reports'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              context.read<ReportsProvider>().refresh();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Consumer<ReportsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(provider.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: provider.refresh,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final maxAmount = provider.totalIncome > provider.totalExpenses
              ? provider.totalIncome
              : provider.totalExpenses;

          return RefreshIndicator(
            onRefresh: provider.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                // MONTH SELECTOR
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: provider.previousMonth,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Text(
                          _formatMonth(provider.selectedMonth),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: provider.canGoNext
                              ? provider.nextMonth
                              : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // MONTHLY OVERVIEW
                Text(
                  'Monthly Overview',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _ReportSummaryCard(
                        title: 'Income',
                        amount: provider.totalIncome,
                        currency: currency,
                        color: Colors.green,
                        icon: Icons.trending_up,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ReportSummaryCard(
                        title: 'Expenses',
                        amount: provider.totalExpenses,
                        currency: currency,
                        color: Colors.red,
                        icon: Icons.trending_down,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                _SavingsCard(
                  amount: provider.monthlySavings,
                  currency: currency,
                  formatAmount: _formatAmount,
                ),

                const SizedBox(height: 24),

                // INCOME VS EXPENSES
                Text(
                  'Income vs Expenses',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _ComparisonBar(
                          title: 'Income',
                          amount: provider.totalIncome,
                          maxAmount: maxAmount,
                          color: Colors.green,
                          currency: currency,
                          formatAmount: _formatAmount,
                        ),
                        const SizedBox(height: 20),
                        _ComparisonBar(
                          title: 'Expenses',
                          amount: provider.totalExpenses,
                          maxAmount: maxAmount,
                          color: Colors.red,
                          currency: currency,
                          formatAmount: _formatAmount,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // EXPENSE CATEGORY BREAKDOWN
                Text(
                  'Expenses by Category',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                if (provider.expenseCategories.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text('No expenses recorded this month.'),
                      ),
                    ),
                  )
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: provider.expenseCategories.map((item) {
                          final category = item['category'] as String;

                          final amount = item['amount'] as int;

                          final percentage = provider.totalExpenses > 0
                              ? amount / provider.totalExpenses
                              : 0.0;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        category,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '$currency ${_formatAmount(amount)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: percentage.clamp(0.0, 1.0),
                                    minHeight: 9,
                                    backgroundColor: Colors.grey.withValues(
                                      alpha: 0.15,
                                    ),
                                    color: Colors.redAccent,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  '${(percentage * 100).toStringAsFixed(1)}%',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}

// SUMMARY CARD
class _ReportSummaryCard extends StatelessWidget {
  final String title;
  final int amount;
  final String currency;
  final Color color;
  final IconData icon;

  const _ReportSummaryCard({
    required this.title,
    required this.amount,
    required this.currency,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(title),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '$currency ${(amount / 100).toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// MONTHLY SAVINGS CARD
class _SavingsCard extends StatelessWidget {
  final int amount;
  final String currency;
  final String Function(int) formatAmount;

  const _SavingsCard({
    required this.amount,
    required this.currency,
    required this.formatAmount,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = amount >= 0;
    final color = isPositive ? Colors.green : Colors.red;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(
                isPositive ? Icons.savings_outlined : Icons.warning_amber,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Monthly Net Savings',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '$currency ${formatAmount(amount.abs())}',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: color, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    isPositive ? 'Positive cash flow' : 'Negative cash flow',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// COMPARISON BAR
class _ComparisonBar extends StatelessWidget {
  final String title;
  final int amount;
  final int maxAmount;
  final Color color;
  final String currency;
  final String Function(int) formatAmount;

  const _ComparisonBar({
    required this.title,
    required this.amount,
    required this.maxAmount,
    required this.color,
    required this.currency,
    required this.formatAmount,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxAmount > 0 ? amount / maxAmount : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('$currency ${formatAmount(amount)}'),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 14,
            backgroundColor: Colors.grey.withValues(alpha: 0.15),
            color: color,
          ),
        ),
      ],
    );
  }
}
