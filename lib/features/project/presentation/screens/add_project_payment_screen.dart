import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/project_providers.dart';

/// Add project payment screen
class AddProjectPaymentScreen extends ConsumerStatefulWidget {
  final String projectId;

  const AddProjectPaymentScreen({
    super.key,
    required this.projectId,
  });

  @override
  ConsumerState<AddProjectPaymentScreen> createState() => _AddProjectPaymentScreenState();
}

class _AddProjectPaymentScreenState extends ConsumerState<AddProjectPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedAccountId;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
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

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an account')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final useCase = ref.read(addProjectPaymentUseCaseProvider);
    final result = await useCase(
      projectId: widget.projectId,
      accountId: _selectedAccountId!,
      amount: double.parse(_amountController.text),
      receivedDate: _selectedDate,
      note: _noteController.text.isEmpty ? null : _noteController.text,
    );

    setState(() {
      _isLoading = false;
    });

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${failure.message}')),
        );
      },
      (paymentId) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment added successfully')),
        );
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectWithFinancialsProvider(widget.projectId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Payment'),
      ),
      body: projectAsync.when(
        data: (projectWithFinancials) {
          final project = projectWithFinancials.project;
          final remaining = projectWithFinancials.remainingAmount;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Project info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Budget: ${project.currency} ${project.totalBudget.toStringAsFixed(2)}',
                          ),
                          Text(
                            'Remaining: ${project.currency} ${remaining.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: remaining < 0 ? Colors.red : Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Account selection
                  Text(
                    'Account',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _AccountDropdown(
                    selectedAccountId: _selectedAccountId,
                    onChanged: (accountId) {
                      setState(() {
                        _selectedAccountId = accountId;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Amount
                  TextFormField(
                    controller: _amountController,
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      prefixText: '${project.currency} ',
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter an amount';
                      }
                      final amount = double.tryParse(value);
                      if (amount == null || amount <= 0) {
                        return 'Please enter a valid amount';
                      }
                      if (projectWithFinancials.totalPaymentsReceived + amount > project.totalBudget) {
                        return 'Payment would exceed budget';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date
                  ListTile(
                    title: const Text('Received Date'),
                    subtitle: Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: _selectDate,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Note
                  TextFormField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitPayment,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading ? const CircularProgressIndicator() : const Text('Add Payment'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

/// Account dropdown widget (placeholder - needs account providers)
class _AccountDropdown extends ConsumerWidget {
  final String? selectedAccountId;
  final ValueChanged<String?> onChanged;

  const _AccountDropdown({
    required this.selectedAccountId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This would use accountsStreamProvider in a real implementation
    // For now, showing placeholder
    return DropdownButtonFormField<String>(
      initialValue: selectedAccountId,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: 'Select account',
      ),
      items: const [
        DropdownMenuItem(
          value: 'account1',
          child: Text('Cash Account'),
        ),
        DropdownMenuItem(
          value: 'account2',
          child: Text('Bank Account'),
        ),
      ],
      onChanged: onChanged,
      validator: (value) {
        if (value == null) {
          return 'Please select an account';
        }
        return null;
      },
    );
  }
}
