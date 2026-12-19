
import 'package:flutter/material.dart';
import 'package:pocket_khata/core/constants/app_color.dart';
import 'package:pocket_khata/screens/settings/settings_screen.dart';
import 'package:pocket_khata/screens/transactions/transaction_screen.dart';
import 'package:pocket_khata/screens/udhaar/udhaar_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/dashboard/balance_card.dart';
import '../../widgets/dashboard/summary_card.dart';
import '../../widgets/dashboard/quick_action_button.dart';
import '../../widgets/dashboard/recent_transaction_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    DashboardTab(),
    TransactionsScreen(),
    UdhaarScreen(),
    SettingsScreen()
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Udhaar',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// DASHBOARD TAB
// --------------------------------------------------

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardProvider>();
    final settingsProvider = context.watch<SettingsProvider>();

    final dashboard = dashboardProvider.dashboard;
    final currency = settingsProvider.settings?.currency ?? 'PKR';

    if (dashboardProvider.isLoading && dashboard == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (dashboardProvider.errorMessage != null && dashboard == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.expense,
                size: 45,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to load dashboard',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  dashboardProvider.loadDashboard();
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (dashboard == null) {
      return const Center(
        child: Text('No dashboard data available'),
      );
    }

    return RefreshIndicator(
      onRefresh: dashboardProvider.loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 25),

            // Header
            const Text(
              'PocketKhata',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Your personal finance overview',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 25),

            // Balance card
            BalanceCard(
              balance: dashboard.currentBalance,
              currency: currency,
            ),

            const SizedBox(height: 25),

            // Income and expense heading
            const Text(
              'Financial Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 15),

            // Income and expense cards
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Total Income',
                    amount: dashboard.totalIncome,
                    currency: currency,
                    icon: Icons.trending_up,
                    color: AppColors.income,
                    backgroundColor: AppColors.incomeLight,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    title: 'Total Expenses',
                    amount: dashboard.totalExpenses,
                    currency: currency,
                    icon: Icons.trending_down,
                    color: AppColors.expense,
                    backgroundColor: AppColors.expenseLight,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Quick actions
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: QuickActionButton(
                    title: 'Transactions',
                    icon: Icons.add_circle_outline,
                    color: AppColors.primary,
                    onTap: () {
                      context.findAncestorStateOfType<
                          _HomeScreenState>()?._onItemTapped(1);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionButton(
                    title: 'Udhaar',
                    icon: Icons.people_outline,
                    color: AppColors.warning,
                    onTap: () {
                      context.findAncestorStateOfType<
                          _HomeScreenState>()?._onItemTapped(2);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Recent transactions heading
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Transactions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.findAncestorStateOfType<
                        _HomeScreenState>()?._onItemTapped(1);
                  },
                  child: const Text('See All'),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Recent transaction list
            if (dashboard.recentTransactions.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 25),
                child: Center(
                  child: Text(
                    'No transactions yet',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              )
            else
              ...dashboard.recentTransactions.map((transaction) {
                final isIncome = transaction.type == 'income';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RecentTransactionItem(
                    title: isIncome ? 'Income' : 'Expense',
                    date: transaction.date,
                    amount: transaction.amount,
                    currency: currency,
                    icon: isIncome
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    isIncome: isIncome,
                  ),
                );
              }),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// TEMPORARY TAB PLACEHOLDERS
// Replace these with your actual screens when ready.
// --------------------------------------------------

class UdhaarTab extends StatelessWidget {
  const UdhaarTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Udhaar Screen'),
    );
  }
}

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Settings Screen'),
    );
  }
}
