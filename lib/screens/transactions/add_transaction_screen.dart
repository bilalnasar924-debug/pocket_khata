

import 'package:flutter/material.dart';
import 'package:pocket_khata/core/constants/app_color.dart';
import 'package:pocket_khata/models/transaction_model.dart';
import 'package:pocket_khata/providers/category_provider.dart';
import 'package:pocket_khata/providers/settings_provider.dart';
import 'package:pocket_khata/providers/transaction_provider.dart';
import 'package:provider/provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? transaction;

  const AddTransactionScreen({
    super.key,
    this.transaction,
  });

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _amountController =
      TextEditingController();

  final TextEditingController _descriptionController =
      TextEditingController();

  String _type = 'expense';
  String _date = _formatDate(DateTime.now());
  int? _selectedCategoryId;
  bool _isSaving = false;

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
@override
void initState() {
  super.initState();

  final transaction = widget.transaction;

  if (transaction != null) {
    _type = transaction.type;
    _selectedCategoryId = transaction.categoryId;
    _date = transaction.date;

    _amountController.text =
        (transaction.amount / 100).toStringAsFixed(2);

    _descriptionController.text =
        transaction.description ?? '';
  }
}

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  int _convertToPaisa(String value) {
  final parts = value.trim().split('.');

  final rupees = parts[0].isEmpty
      ? 0
      : int.parse(parts[0]);

  final paisa = parts.length > 1
      ? int.parse(parts[1].padRight(2, '0'))
      : 0;

  return rupees * 100 + paisa;
}

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_date),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (selected != null && mounted) {
      setState(() {
        _date = _formatDate(selected);
      });
    }
  }

  
Future<void> _saveTransaction() async {
  if (!_formKey.currentState!.validate()) return;

  if (_selectedCategoryId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please select a category'),
      ),
    );
    return;
  }

  setState(() {
    _isSaving = true;
  });

  final isEditing = widget.transaction != null;

  try {
    final transaction = TransactionModel(
      id: widget.transaction?.id,
      type: _type,
      categoryId: _selectedCategoryId!,
      amount: _convertToPaisa(_amountController.text),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      date: _date,
    );

    final provider = context.read<TransactionProvider>();

    if (isEditing) {
      await provider.updateTransaction(transaction);
    } else {
      await provider.addTransaction(transaction);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing
              ? 'Transaction updated successfully'
              : 'Transaction added successfully',
        ),
        backgroundColor: AppColors.income,
      ),
    );

    Navigator.pop(context, true);
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to save transaction: $e'),
        backgroundColor: AppColors.expense,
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
    final categoryProvider = context.watch<CategoryProvider>();
    final settingsProvider = context.watch<SettingsProvider>();

    final currency = settingsProvider.settings?.currency ?? 'PKR';

    final categories = categoryProvider.categories
        .where((category) => category.type == _type)
        .toList();

   
    if (_selectedCategoryId != null &&
        !categories.any((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId = null;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title:  Text( widget.transaction == null ? "Add Transaction" : "Edit Transaction",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: categoryProvider.isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Transaction type
                      const Text(
                        'Transaction Type',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _typeButton(
                              title: 'Expense',
                              type: 'expense',
                              icon: Icons.arrow_upward,
                              color: AppColors.expense,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _typeButton(
                              title: 'Income',
                              type: 'income',
                              icon: Icons.arrow_downward,
                              color: AppColors.income,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // Amount
                      const Text(
                        'Amount',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _amountController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          prefixText: '$currency ',
                          hintText: '0.00',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter an amount';
                          }

                          final amount = double.tryParse(value.trim());

                          if (amount == null || !amount.isFinite ||
                              amount <= 0) {
                            return 'Enter a valid amount';
                          }

                          if (value.trim().contains('.') &&
                              value.trim().split('.').last.length > 2) {
                            return 'Maximum 2 decimal places allowed';
                          }

                          if (_convertToPaisa(value.trim()) <= 0) {
                            return 'Enter a valid amount';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Category',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<int>(
                        value: _selectedCategoryId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          hintText: 'Select category',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: categories.map((category) {
                          return DropdownMenuItem<int>(
                            value: category.id,
                            child: Text(category.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategoryId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select a category';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 25),

                 
                      const Text(
                        'Date',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 10),

                      InkWell(
                        onTap: _selectDate,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: AppColors.border,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 12),
                              Text(_date),
                              const Spacer(),
                              const Icon(
                                Icons.arrow_drop_down,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'Description (Optional)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Enter transaction details',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 35),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed:
                              _isSaving ? null : _saveTransaction,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text( widget.transaction == null ? "Add Transaction" : "Update Transaction",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _typeButton({
    required String title,
    required String type,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _type == type;

    return InkWell(
      onTap: _isSaving
          ? null
          : () {
              setState(() {
                _type = type;
                _selectedCategoryId = null;
              });
            },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : Colors.white,
          border: Border.all(
            color: isSelected ? color : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}