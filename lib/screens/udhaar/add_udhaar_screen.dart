
import 'package:flutter/material.dart';
import 'package:pocket_khata/models/udhaar_model.dart';
import 'package:pocket_khata/providers/udhaar_provider.dart';
import 'package:pocket_khata/providers/dashboard_provider.dart';
import 'package:pocket_khata/providers/settings_provider.dart';
import 'package:provider/provider.dart';

class AddUdhaarScreen extends StatefulWidget {
  final UdhaarModel? udhaar;
  final int totalRepaid;

  const AddUdhaarScreen({
    super.key,
    this.udhaar,
    this.totalRepaid = 0,
  });

  @override
  State<AddUdhaarScreen> createState() => _AddUdhaarScreenState();
}

class _AddUdhaarScreenState extends State<AddUdhaarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _personController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _type = 'lent';
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  bool get _isEditing => widget.udhaar != null;

  @override
  void initState() {
    super.initState();

    final existing = widget.udhaar;

    if (existing != null) {
      _personController.text = existing.personName;
      _amountController.text =
          (existing.amount / 100).toStringAsFixed(2);
      _descriptionController.text = existing.description ?? '';
      _type = existing.type;

      _selectedDate = DateTime.tryParse(existing.date) ?? DateTime.now();
    }
  }

  @override
  void dispose() {
    _personController.dispose();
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

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveUdhaar() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = _convertToPaisa(_amountController.text);

    setState(() {
      _isSaving = true;
    });

    try {
      final udhaar = UdhaarModel(
        id: widget.udhaar?.id,
        personName: _personController.text.trim(),
        type: _type,
        amount: amount,
        date: _formatDate(_selectedDate),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        isSettled: widget.udhaar?.isSettled ?? false,
      );

      final provider = context.read<UdhaarProvider>();

      if (_isEditing) {
        await provider.updateUdhaar(udhaar);
      } else {
        await provider.addUdhaar(udhaar);
      }

      if (!mounted) return;

      await context.read<DashboardProvider>().loadDashboard();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Udhaar updated successfully'
                : 'Udhaar added successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Operation failed: $e'),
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
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>().settings;
    final currency = settings?.currency ?? 'PKR';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Udhaar' : 'Add Udhaar'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_isEditing) ...[
                Text(
                  'Transaction Type',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Money Lent')),
                        selected: _type == 'lent',
                        onSelected: (_) {
                          setState(() => _type = 'lent');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Money Borrowed')),
                        selected: _type == 'borrowed',
                        onSelected: (_) {
                          setState(() => _type = 'borrowed');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ] else ...[
                Text(
                  'Type: ${_type == 'lent' ? 'Money Lent' : 'Money Borrowed'}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
              ],

              TextFormField(
                controller: _personController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Person Name',
                  hintText: 'Enter person name',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a person name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Amount',
                  hintText: 'Enter amount',
                  prefixText: '$currency ',
                  prefixIcon: const Icon(Icons.currency_exchange),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an amount';
                  }

                  final parsed = double.tryParse(value.trim());

                  if (parsed == null ||
                      !parsed.isFinite ||
                      parsed <= 0) {
                    return 'Enter a valid amount greater than zero';
                  }

                  if (value.trim().contains('.') &&
                      value.trim().split('.').last.length > 2) {
                    return 'Maximum 2 decimal places allowed';
                  }

                  final amountInPaisa = (parsed * 100).round();

                  if (_isEditing &&
                      amountInPaisa < widget.totalRepaid) {
                    return 'Amount cannot be less than the amount already repaid';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_month),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(_formatDate(_selectedDate)),
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Add a note',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveUdhaar,
                  icon: _isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isSaving
                        ? 'Saving...'
                        : _isEditing
                            ? 'Update Udhaar'
                            : 'Save Udhaar',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
