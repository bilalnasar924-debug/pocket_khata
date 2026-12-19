import 'package:flutter/material.dart';
import 'package:pocket_khata/models/udhaar_model.dart';
import 'package:pocket_khata/providers/udhaar_provider.dart';
import 'package:pocket_khata/providers/settings_provider.dart';
import 'package:pocket_khata/screens/udhaar/add_udhaar_screen.dart';
import 'package:pocket_khata/screens/udhaar/udhaar_details_screen.dart';
import 'package:provider/provider.dart';

class UdhaarScreen extends StatefulWidget {
  const UdhaarScreen({super.key});

  @override
  State<UdhaarScreen> createState() => _UdhaarScreenState();
}

class _UdhaarScreenState extends State<UdhaarScreen> {
  String _selectedFilter = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<UdhaarProvider>().loadUdhaar();
    });
  }

  String _formatAmount(int amount) {
    return (amount / 100).toStringAsFixed(2);
  }

  String _formatDate(String date) {
    try {
      final parsedDate = DateTime.parse(date);

      return '${parsedDate.day.toString().padLeft(2, '0')}/'
          '${parsedDate.month.toString().padLeft(2, '0')}/'
          '${parsedDate.year}';
    } catch (_) {
      return date;
    }
  }

  Future<void> _addUdhaar() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddUdhaarScreen()),
    );

    if (result == true && mounted) {
      await context.read<UdhaarProvider>().loadUdhaar();
    }
  }

  Future<void> _openDetails(UdhaarModel udhaar) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UdhaarDetailsScreen(udhaar: udhaar)),
    );

    if (mounted) {
      // Refresh outstanding amounts after repayments or editing.
      await context.read<UdhaarProvider>().loadUdhaar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final currency =
        context.watch<SettingsProvider>().settings?.currency ?? 'PKR';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Udhaar'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<UdhaarProvider>().loadUdhaar();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<UdhaarProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.udhaarList.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.udhaarList.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    Text(provider.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => provider.loadUdhaar(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final allUdhaars = provider.udhaarList;

          // These totals use remaining balances after repayments.
          final totalLent = provider.totalOutstandingLent;
          final totalBorrowed = provider.totalOutstandingBorrowed;

          // Apply type filter and name/description search.
          final filteredUdhaars = allUdhaars.where((item) {
            final matchesType =
                _selectedFilter == 'all' || item.type == _selectedFilter;

            final query = _searchQuery.trim().toLowerCase();

            final matchesSearch =
                query.isEmpty ||
                item.personName.toLowerCase().contains(query) ||
                (item.description?.toLowerCase().contains(query) ?? false);

            return matchesType && matchesSearch;
          }).toList();

          return RefreshIndicator(
            onRefresh: () => provider.loadUdhaar(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Outstanding summary cards.
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Still Owed to You',
                        amount: totalLent,
                        currency: currency,
                        color: Colors.green,
                        icon: Icons.arrow_upward,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'You Still Owe',
                        amount: totalBorrowed,
                        currency: currency,
                        color: Colors.red,
                        icon: Icons.arrow_downward,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Text(
                  'Udhaar History',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                // Search field.
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by person name...',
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Type filters.
                Wrap(
                  spacing: 8,
                  children: [
                    _filterChip('All', 'all'),
                    _filterChip('Lent', 'lent'),
                    _filterChip('Borrowed', 'borrowed'),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  '${filteredUdhaars.length} records',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 8),

                if (filteredUdhaars.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Column(
                      children: [
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 64,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'No matching records found'
                              : 'No Udhaar records found',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'Try another person name.'
                              : 'Add money you lent or borrowed.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...filteredUdhaars.map((udhaar) {
                    final remaining = provider.remainingAmountFor(udhaar);

                    return GestureDetector(
                      onTap: () => _openDetails(udhaar),
                      child: _UdhaarCard(
                        udhaar: udhaar,
                        remainingAmount: remaining,
                        currency: currency,
                        formatAmount: _formatAmount,
                        formatDate: _formatDate,
                      ),
                    );
                  }),

                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'udhaar_add_fab',
        onPressed: _addUdhaar,
        icon: const Icon(Icons.add),
        label: const Text('Add Udhaar'),
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedFilter == value,
      onSelected: (_) {
        setState(() {
          _selectedFilter = value;
        });
      },
    );
  }
}

// SUMMARY CARD
class _SummaryCard extends StatelessWidget {
  final String title;
  final int amount;
  final String currency;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.currency,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(title, style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(
              '$currency ${(amount / 100).toStringAsFixed(2)}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// UDHAAR RECORD CARD
class _UdhaarCard extends StatelessWidget {
  final UdhaarModel udhaar;
  final int remainingAmount;
  final String currency;
  final String Function(int) formatAmount;
  final String Function(String) formatDate;

  const _UdhaarCard({
    required this.udhaar,
    required this.remainingAmount,
    required this.currency,
    required this.formatAmount,
    required this.formatDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isLent = udhaar.type == 'lent';
    final isSettled = remainingAmount <= 0;

    final color = isLent ? Colors.green : Colors.red;
    final label = isLent ? 'You Lent' : 'You Borrowed';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(
                isLent ? Icons.arrow_upward : Icons.arrow_downward,
                color: color,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    udhaar.personName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    '$label • ${formatDate(udhaar.date)}',
                    style: theme.textTheme.bodySmall,
                  ),

                  if (udhaar.description != null &&
                      udhaar.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      udhaar.description!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],

                  const SizedBox(height: 6),

                  Text(
                    isSettled ? 'Settled' : 'Outstanding',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isSettled ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$currency ${formatAmount(remainingAmount)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Remaining',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
