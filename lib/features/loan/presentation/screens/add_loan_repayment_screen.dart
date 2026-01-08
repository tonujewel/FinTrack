import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/loan_providers.dart';
import '../../../account/presentation/providers/account_providers.dart';

/// Add loan repayment screen
class AddLoanRepaymentScreen extends ConsumerStatefulWidget {
  final String loanId;

  const AddLoanRepaymentScreen({
    super.key,
    required this.loanId,
  });

  @override
  ConsumerState<AddLoanRepaymentScreen> createState() => _AddLoanRepaymentScreenState();
}

class _AddLoanRepaymentScreenState extends ConsumerState<AddLoanRepaymentScreen> {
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

  Future<void> _addRepayment() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an account')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final useCase = ref.read(addLoanRepaymentUseCaseProvider);
      final result = await useCase(
        loanId: widget.loanId,
        accountId: _selectedAccountId!,
        amount: double.parse(_amountController.text),
        date: _selectedDate,
        note: _noteController.text.isEmpty ? null : _noteController.text,
      );

      result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
            );
          }
        },
        (transactionId) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Repayment added successfully')),
            );
            context.pop();
          }
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loanAsync = ref.watch(loanWithBalanceProvider(widget.loanId));
    final accountsAsync = ref.watch(accountsWithBalancesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Repayment'),
      ),
      body: loanAsync.when(
        data: (loanWithBalance) {
          final loan = loanWithBalance.loan;
          final remainingBalance = loanWithBalance.remainingBalance;

          return accountsAsync.when(
            data: (accountsWithBalances) {
              if (accountsWithBalances.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.account_balance_wallet, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No accounts available',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Create an account first',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Loan Info Card
                    Card(
                      color: Colors.blue.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Loan Details',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Principal Amount:'),
                                Text(
                                  '\$${loan.principalAmount.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Repaid:'),
                                Text(
                                  '\$${loanWithBalance.totalRepaid.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Remaining Balance:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '\$${remainingBalance.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.blue.shade900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Account Selection
                    DropdownButtonFormField<String>(
                      initialValue: _selectedAccountId,
                      decoration: const InputDecoration(
                        labelText: 'Account',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.account_balance_wallet),
                      ),
                      items: accountsWithBalances.map((accountWithBalance) {
                        final account = accountWithBalance.account;
                        final balance = accountWithBalance.currentBalance;
                        return DropdownMenuItem(
                          value: account.id,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(account.name),
                              ),
                              Text(
                                '${account.currency} ${balance.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: balance >= 0 ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedAccountId = value);
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Please select an account';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Amount
                    TextFormField(
                      controller: _amountController,
                      decoration: InputDecoration(
                        labelText: 'Repayment Amount',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.attach_money),
                        helperText: 'Max: \$${remainingBalance.toStringAsFixed(2)}',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Amount is required';
                        }
                        final amount = double.tryParse(value);
                        if (amount == null || amount <= 0) {
                          return 'Please enter a valid amount greater than zero';
                        }
                        if (amount > remainingBalance) {
                          return 'Amount exceeds remaining balance';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Quick Amount Buttons
                    Wrap(
                      spacing: 8,
                      children: [
                        if (remainingBalance >= 100) _buildQuickAmountButton(100),
                        if (remainingBalance >= 500) _buildQuickAmountButton(500),
                        if (remainingBalance >= 1000) _buildQuickAmountButton(1000),
                        _buildQuickAmountButton(remainingBalance, label: 'Full'),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Date
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Repayment Date'),
                      subtitle: Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _selectDate,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Note
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Note (Optional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.note),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),

                    // Add Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _addRepayment,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Add Repayment', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAmountButton(double amount, {String? label}) {
    return OutlinedButton(
      onPressed: () {
        _amountController.text = amount.toStringAsFixed(2);
      },
      child: Text(label ?? '\$${amount.toStringAsFixed(0)}'),
    );
  }
}
