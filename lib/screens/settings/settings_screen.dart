

import 'package:flutter/material.dart';
import 'package:pocket_khata/providers/settings_provider.dart';
import 'package:pocket_khata/providers/dashboard_provider.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _openingBalanceController = TextEditingController();

  bool _initialized = false;
  bool _isSaving = false;

  final Map<String, String> _currencies = {
    'PKR': 'Pakistani Rupee (PKR)',
    'USD': 'US Dollar (USD)',
    'EUR': 'Euro (EUR)',
    'GBP': 'British Pound (GBP)',
    'INR': 'Indian Rupee (INR)',
    'SAR': 'Saudi Riyal (SAR)',
    'AED': 'UAE Dirham (AED)',
  };

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<SettingsProvider>();

      if (provider.settings == null && !provider.isLoading) {
        provider.loadSettings();
      }
    });
  }

  @override
  void dispose() {
    _openingBalanceController.dispose();
    super.dispose();
  }

  void _initializeBalance(int amount) {
    if (_initialized) return;

    _openingBalanceController.text = (amount / 100).toStringAsFixed(2);
    _initialized = true;
  }

  Future<void> _saveOpeningBalance() async {
    if (!_formKey.currentState!.validate()) return;

    final rupees = double.parse(
      _openingBalanceController.text.trim(),
    );

    final amountInPaisa = (rupees * 100).round();

    setState(() {
      _isSaving = true;
    });

    try {
      await context
          .read<SettingsProvider>()
          .updateOpeningBalance(amountInPaisa);

      if (!mounted) return;

      await context.read<DashboardProvider>().loadDashboard();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Opening balance updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update opening balance: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _changeCurrency(String currency) async {
    try {
      await context.read<SettingsProvider>().updateCurrency(currency);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Currency changed to $currency'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update currency: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _resetSettings() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset Settings?'),
          content: const Text(
            'This will reset your opening balance to 0 '
            'and currency to PKR. Your transactions and '
            'other financial records will not be deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<SettingsProvider>().resetSettings();

      if (!mounted) return;

      _openingBalanceController.text = '0.00';
      _initialized = true;

      await context.read<DashboardProvider>().loadDashboard();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings reset successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to reset settings: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        final settings = settingsProvider.settings;

        if (settings != null) {
          _initializeBalance(settings.openingBalance);
        }

        if (settingsProvider.isLoading && settings == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (settings == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Settings'),
            ),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    settingsProvider.errorMessage ??
                        'Unable to load settings',
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      settingsProvider.loadSettings();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
            centerTitle: false,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Financial Settings',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // Opening Balance
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.account_balance_wallet_outlined,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Opening Balance',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Set the amount of money you had before '
                            'starting to use PocketKhata.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            controller: _openingBalanceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Opening Balance',
                              prefixText: 'Rs. ',
                              hintText: '0.00',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter an opening balance';
                              }

                              final amount = double.tryParse(value.trim());

                              if (amount == null ||
                                  !amount.isFinite ||
                                  amount < 0) {
                                return 'Enter a valid non-negative amount';
                              }

                              if (value.trim().contains('.') &&
                                  value.trim().split('.').last.length > 2) {
                                return 'Maximum 2 decimal places allowed';
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _isSaving
                                  ? null
                                  : _saveOpeningBalance,
                              icon: _isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined),
                              label: Text(
                                _isSaving ? 'Saving...' : 'Save Balance',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Currency
                Text(
                  'Preferences',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.currency_exchange,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Default Currency',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Choose the currency used to display amounts.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: settings.currency,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Currency',
                          ),
                          items: _currencies.entries.map((entry) {
                            return DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null &&
                                value != settings.currency) {
                              _changeCurrency(value);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // App Information
                Text(
                  'About',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.account_balance,
                      color: colors.primary,
                    ),
                    title: const Text('PocketKhata'),
                    subtitle: const Text(
                      'Your personal offline expense manager',
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Reset
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.restart_alt,
                      color: Colors.red,
                    ),
                    title: const Text('Reset Settings'),
                    subtitle: const Text(
                      'Restore opening balance and currency defaults',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _resetSettings,
                  ),
                ),

                const SizedBox(height: 24),

                Center(
                  child: Text(
                    'PocketKhata • Offline Finance Manager',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}
