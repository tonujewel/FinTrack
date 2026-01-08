import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/account_providers.dart';

/// Transfer between accounts screen
class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String? _fromAccountId;
  String? _toAccountId;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _performTransfer() async {
    if (!_formKey.currentState!.validate()) return;

    if (_fromAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select source account')),
      );
      return;
    }

    if (_toAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select destination account')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final useCase = ref.read(transferBetweenAccountsUseCaseProvider);
      final result = await useCase(
        fromAccountId: _fromAccountId!,
        toAccountId: _toAccountId!,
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
        (transferId) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Transfer completed successfully')),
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
    final accountsAsync = ref.watch(accountsWithBalancesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transfer Money'),
      ),
      body: accountsAsync.when(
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
                    'Create at least 2 accounts to transfer money',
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
                // From Account
                DropdownButtonFormField<String>(
                  initialValue: _fromAccountId,
                  decoration: const InputDecoration(
                    labelText: 'From Account',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.arrow_upward),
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
                    setState(() => _fromAccountId = value);
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select source account';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Swap Button
                Center(
                  child: IconButton(
                    icon: const Icon(Icons.swap_vert, size: 32),
                    onPressed: () {
                      setState(() {
                        final temp = _fromAccountId;
                        _fromAccountId = _toAccountId;
                        _toAccountId = temp;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // To Account
                DropdownButtonFormField<String>(
                  initialValue: _toAccountId,
                  decoration: const InputDecoration(
                    labelText: 'To Account',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.arrow_downward),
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
                    setState(() => _toAccountId = value);
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select destination account';
                    }
                    if (value == _fromAccountId) {
                      return 'Cannot transfer to the same account';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Amount
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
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

                    // Check if source account has sufficient balance
                    if (_fromAccountId != null) {
                      final fromAccount = accountsWithBalances.firstWhere(
                        (a) => a.account.id == _fromAccountId,
                      );
                      if (fromAccount.currentBalance < amount) {
                        return 'Insufficient balance in source account';
                      }
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Date
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Transfer Date'),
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

                // Transfer Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _performTransfer,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Transfer', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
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
}
