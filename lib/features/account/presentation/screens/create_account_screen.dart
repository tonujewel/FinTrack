import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/account_providers.dart';
import '../../../../core/constants/constants.dart';

/// Create account screen
class CreateAccountScreen extends ConsumerStatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  ConsumerState<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends ConsumerState<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _openingBalanceController = TextEditingController();
  final _noteController = TextEditingController();
  final _creditLimitController = TextEditingController();
  final _billingCycleDayController = TextEditingController();
  final _dueDayController = TextEditingController();
  final _interestRateController = TextEditingController();

  AccountType _selectedType = AccountType.cash;
  String _selectedCurrency = 'USD';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _openingBalanceController.dispose();
    _noteController.dispose();
    _creditLimitController.dispose();
    _billingCycleDayController.dispose();
    _dueDayController.dispose();
    _interestRateController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (_selectedType == AccountType.card) {
        // Create card account
        final useCase = ref.read(createCardAccountUseCaseProvider);
        final result = await useCase(
          name: _nameController.text,
          currency: _selectedCurrency,
          openingBalance: double.tryParse(_openingBalanceController.text) ?? 0,
          creditLimit: double.tryParse(_creditLimitController.text) ?? 0,
          billingCycleDay: int.tryParse(_billingCycleDayController.text) ?? 1,
          dueDay: int.tryParse(_dueDayController.text) ?? 1,
          interestRate: double.tryParse(_interestRateController.text) ?? 0,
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
          (accountId) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Card account created successfully')),
              );
              context.pop();
            }
          },
        );
      } else {
        // Create regular account
        final useCase = ref.read(createAccountUseCaseProvider);
        final result = await useCase(
          name: _nameController.text,
          type: _selectedType,
          currency: _selectedCurrency,
          openingBalance: double.tryParse(_openingBalanceController.text) ?? 0,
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
          (accountId) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account created successfully')),
              );
              context.pop();
            }
          },
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Account Type
            DropdownButtonFormField<AccountType>(
              initialValue: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Account Type',
                border: OutlineInputBorder(),
              ),
              items: AccountType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getAccountTypeLabel(type)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedType = value);
                }
              },
            ),
            const SizedBox(height: 16),

            // Account Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Account Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Account name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Currency
            DropdownButtonFormField<String>(
              initialValue: _selectedCurrency,
              decoration: const InputDecoration(
                labelText: 'Currency',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'USD', child: Text('USD - US Dollar')),
                DropdownMenuItem(value: 'EUR', child: Text('EUR - Euro')),
                DropdownMenuItem(value: 'GBP', child: Text('GBP - British Pound')),
                DropdownMenuItem(value: 'BDT', child: Text('BDT - Bangladeshi Taka')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCurrency = value);
                }
              },
            ),
            const SizedBox(height: 16),

            // Opening Balance
            TextFormField(
              controller: _openingBalanceController,
              decoration: const InputDecoration(
                labelText: 'Opening Balance',
                border: OutlineInputBorder(),
                prefixText: '\$ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'Please enter a valid number';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Card-specific fields
            if (_selectedType == AccountType.card) ...[
              const Divider(),
              const Text(
                'Card Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Credit Limit
              TextFormField(
                controller: _creditLimitController,
                decoration: const InputDecoration(
                  labelText: 'Credit Limit',
                  border: OutlineInputBorder(),
                  prefixText: '\$ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Credit limit is required for card accounts';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Please enter a valid credit limit';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Billing Cycle Day
              TextFormField(
                controller: _billingCycleDayController,
                decoration: const InputDecoration(
                  labelText: 'Billing Cycle Day (1-31)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Billing cycle day is required';
                  }
                  final day = int.tryParse(value);
                  if (day == null || day < 1 || day > 31) {
                    return 'Please enter a day between 1 and 31';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Due Day
              TextFormField(
                controller: _dueDayController,
                decoration: const InputDecoration(
                  labelText: 'Payment Due Day (1-31)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Due day is required';
                  }
                  final day = int.tryParse(value);
                  if (day == null || day < 1 || day > 31) {
                    return 'Please enter a day between 1 and 31';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Interest Rate
              TextFormField(
                controller: _interestRateController,
                decoration: const InputDecoration(
                  labelText: 'Interest Rate (%)',
                  border: OutlineInputBorder(),
                  suffixText: '%',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final rate = double.tryParse(value);
                    if (rate == null || rate < 0) {
                      return 'Please enter a valid interest rate';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
            ],

            // Note
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Create Button
            ElevatedButton(
              onPressed: _isLoading ? null : _createAccount,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create Account', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  String _getAccountTypeLabel(AccountType type) {
    switch (type) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.bank:
        return 'Bank Account';
      case AccountType.card:
        return 'Credit Card';
      case AccountType.mfs:
        return 'Mobile Wallet';
    }
  }
}
