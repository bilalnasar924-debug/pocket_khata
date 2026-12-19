

import 'package:flutter/material.dart';
import 'package:pocket_khata/models/repayment_model.dart';
import 'package:pocket_khata/models/udhaar_model.dart';
import 'package:pocket_khata/providers/dashboard_provider.dart';
import 'package:pocket_khata/providers/repayment_provider.dart';
import 'package:pocket_khata/providers/settings_provider.dart';
import 'package:pocket_khata/providers/udhaar_provider.dart';
import 'package:pocket_khata/screens/udhaar/add_udhaar_screen.dart';
import 'package:provider/provider.dart';

class UdhaarDetailsScreen extends StatefulWidget {
  final UdhaarModel udhaar;

  const UdhaarDetailsScreen({
    super.key,
    required this.udhaar,
  });

  @override
  State<UdhaarDetailsScreen> createState() =>
      _UdhaarDetailsScreenState();
}

class _UdhaarDetailsScreenState extends State<UdhaarDetailsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context
          .read<RepaymentProvider>()
          .fetchRepaymentDetails(widget.udhaar.id!);
    });
  }

  String _formatAmount(int amount) {
    return (amount / 100).toStringAsFixed(2);
  }

  String _formatDate(String date) {
    try {
      final parsed = DateTime.parse(date);
      return '${parsed.day.toString().padLeft(2, '0')}/'
          '${parsed.month.toString().padLeft(2, '0')}/'
          '${parsed.year}';
    } catch (_) {
      return date;
    }
  }

  Future<void> _addRepayment(int remainingAmount) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _AddRepaymentDialog(
        udhaarId: widget.udhaar.id!,
        remainingAmount: remainingAmount,
      ),
    );

    if (result == true && mounted) {
      await context.read<DashboardProvider>().loadDashboard();
      await context.read<UdhaarProvider>().loadUdhaar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final currency =
        context.watch<SettingsProvider>().settings?.currency ?? 'PKR';

    final isLent = widget.udhaar.type == 'lent';

    return Scaffold(
      appBar: AppBar(
  title: const Text('Udhaar Details'),
  actions: [
    IconButton(
      tooltip: 'Edit Udhaar',
      icon: const Icon(Icons.edit_outlined),
      onPressed: () async {
        final result = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => AddUdhaarScreen(
              udhaar: widget.udhaar,
              totalRepaid: context
                  .read<RepaymentProvider>()
                  .totalRepaid,
            ),
          ),
        );

        if (result == true && mounted) {
          await context
              .read<RepaymentProvider>()
              .fetchRepaymentDetails(widget.udhaar.id!);

          await context.read<UdhaarProvider>().loadUdhaar();

          await context.read<DashboardProvider>().loadDashboard();
        }
      },
    ),
  ],
),
      body: Consumer<RepaymentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.repayments.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.errorMessage != null &&
              provider.repayments.isEmpty &&
              provider.totalRepaid == 0) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      provider.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        provider.fetchRepaymentDetails(
                          widget.udhaar.id!,
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final originalAmount = widget.udhaar.amount;
          final totalRepaid = provider.totalRepaid;
          final remainingAmount = provider.remainingAmount;

          final isSettled = remainingAmount == 0;

          final progress = originalAmount > 0
              ? (totalRepaid / originalAmount).clamp(0.0, 1.0)
              : 0.0;

          final typeColor = isLent ? Colors.green : Colors.red;

          return RefreshIndicator(
            onRefresh: () async {
              await provider.fetchRepaymentDetails(
                widget.udhaar.id!,
              );
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Person information
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor:
                              typeColor.withValues(alpha: 0.12),
                          child: Icon(
                            isLent
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            size: 30,
                            color: typeColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.udhaar.personName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isLent ? 'Money Lent' : 'Money Borrowed',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: typeColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Date: ${_formatDate(widget.udhaar.date)}',
                          style: theme.textTheme.bodySmall,
                        ),
                        if (widget.udhaar.description != null &&
                            widget.udhaar.description!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            widget.udhaar.description!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                        const SizedBox(height: 12),
                        Chip(
                          avatar: Icon(
                            isSettled
                                ? Icons.check_circle
                                : Icons.pending_actions,
                            size: 18,
                            color: isSettled
                                ? Colors.green
                                : Colors.orange,
                          ),
                          label: Text(
                            isSettled ? 'Settled' : 'Outstanding',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Remaining balance
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Remaining Balance',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$currency ${_formatAmount(remainingAmount)}',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isSettled
                                ? Colors.green
                                : colors.primary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor:
                                colors.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(progress * 100).toStringAsFixed(1)}% repaid',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Amount summary
                Row(
                  children: [
                    Expanded(
                      child: _AmountCard(
                        title: 'Original',
                        amount: originalAmount,
                        currency: currency,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AmountCard(
                        title: 'Repaid',
                        amount: totalRepaid,
                        currency: currency,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Repayment button
                if (!isSettled)
                  SizedBox(
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: provider.isLoading
                          ? null
                          : () => _addRepayment(remainingAmount),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Repayment'),
                    ),
                  ),

                if (isSettled)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'This Udhaar has been fully settled.',
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                Text(
                  'Repayment History',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (provider.repayments.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 48,
                          ),
                          SizedBox(height: 12),
                          Text('No repayments yet'),
                        ],
                      ),
                    ),
                  )
                else
                  ...provider.repayments.map(
                    (repayment) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(
                            Icons.check,
                            color: Colors.green,
                          ),
                        ),
                        title: Text(
                          '$currency ${_formatAmount(repayment.amount)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        subtitle: Text(
                          _formatDate(repayment.date),
                        ),
                        trailing: const Text(
                          'Paid',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AmountCard extends StatelessWidget {
  final String title;
  final int amount;
  final String currency;
  final Color color;

  const _AmountCard({
    required this.title,
    required this.amount,
    required this.currency,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            const SizedBox(height: 8),
            Text(
              '$currency ${(amount / 100).toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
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

class _AddRepaymentDialog extends StatefulWidget {
  final int udhaarId;
  final int remainingAmount;

  const _AddRepaymentDialog({
    required this.udhaarId,
    required this.remainingAmount,
  });

  @override
  State<_AddRepaymentDialog> createState() =>
      _AddRepaymentDialogState();
}

class _AddRepaymentDialogState extends State<_AddRepaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  int _convertToPaisa(String value) {
    final parts = value.trim().split('.');
    final rupees = parts[0].isEmpty ? 0 : int.parse(parts[0]);
    final paisa = parts.length > 1
        ? int.parse(parts[1].padRight(2, '0'))
        : 0;

    return rupees * 100 + paisa;
  }

  String _today() {
    final date = DateTime.now();
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = _convertToPaisa(_amountController.text);

    setState(() {
      _isSaving = true;
    });

    try {
      final repayment = RepaymentModel(
        udhaarId: widget.udhaarId,
        amount: amount,
        date: _today(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      );

      await context.read<RepaymentProvider>().addRepayment(repayment);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add repayment: $e'),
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

  @override
  Widget build(BuildContext context) {
    final currency =
        context.watch<SettingsProvider>().settings?.currency ?? 'PKR';

    return AlertDialog(
      title: const Text('Add Repayment'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Remaining: $currency '
                  '${(widget.remainingAmount / 100).toStringAsFixed(2)}',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Repayment Amount',
                  prefixText: '$currency ',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter repayment amount';
                  }

                  final parsed = double.tryParse(value.trim());

                  if (parsed == null ||
                      !parsed.isFinite ||
                      parsed <= 0) {
                    return 'Enter a valid amount';
                  }

                  if (value.trim().contains('.') &&
                      value.trim().split('.').last.length > 2) {
                    return 'Maximum 2 decimal places allowed';
                  }

                  final amount = parsed * 100;

                  if (amount > widget.remainingAmount) {
                    return 'Cannot exceed remaining balance';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving
              ? null
              : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
