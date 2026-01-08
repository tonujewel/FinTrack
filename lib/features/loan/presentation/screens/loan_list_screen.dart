import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/loan_providers.dart';
import '../../../../core/constants/constants.dart';

/// Loan list screen showing all loans with balances
class LoanListScreen extends ConsumerWidget {
  const LoanListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loansAsync = ref.watch(loansWithBalancesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loans'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/loans/create'),
          ),
        ],
      ),
      body: loansAsync.when(
        data: (loansWithBalances) {
          if (loansWithBalances.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_balance, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No loans yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap + to create your first loan',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Separate loans by type
          final loansGiven = loansWithBalances.where((l) => l.loan.loanType == LoanType.given).toList();
          final loansTaken = loansWithBalances.where((l) => l.loan.loanType == LoanType.taken).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (loansGiven.isNotEmpty) ...[
                const Text(
                  'Loans Given',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...loansGiven.map((loanWithBalance) => _buildLoanCard(
                      context,
                      loanWithBalance,
                      isGiven: true,
                    )),
                const SizedBox(height: 24),
              ],
              if (loansTaken.isNotEmpty) ...[
                const Text(
                  'Loans Taken',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...loansTaken.map((loanWithBalance) => _buildLoanCard(
                      context,
                      loanWithBalance,
                      isGiven: false,
                    )),
              ],
            ],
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
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(loansWithBalancesStreamProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoanCard(
    BuildContext context,
    dynamic loanWithBalance, {
    required bool isGiven,
  }) {
    final loan = loanWithBalance.loan;
    final remainingBalance = loanWithBalance.remainingBalance;
    final totalRepaid = loanWithBalance.totalRepaid;
    final totalInterestPaid = loanWithBalance.totalInterestPaid;
    final progress = loan.principalAmount > 0 ? totalRepaid / loan.principalAmount : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/loans/${loan.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isGiven ? Colors.green : Colors.orange,
                    child: Icon(
                      isGiven ? Icons.arrow_upward : Icons.arrow_downward,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Contact ID: ${loan.contactId.substring(0, 8)}...',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          loan.status == LoanStatus.active ? 'Active' : 'Closed',
                          style: TextStyle(
                            color: loan.status == LoanStatus.active ? Colors.green : Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${remainingBalance.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: remainingBalance > 0 ? (isGiven ? Colors.green : Colors.red) : Colors.grey,
                        ),
                      ),
                      Text(
                        'of \$${loan.principalAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  isGiven ? Colors.green : Colors.orange,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Repaid: \$${totalRepaid.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Text(
                    'Interest: \$${totalInterestPaid.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              if (loan.interestRate > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'Interest Rate: ${loan.interestRate.toStringAsFixed(2)}%',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
              if (loan.dueDate != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Due: ${loan.dueDate!.day}/${loan.dueDate!.month}/${loan.dueDate!.year}',
                  style: TextStyle(
                    fontSize: 12,
                    color: loan.dueDate!.isBefore(DateTime.now()) ? Colors.red : Colors.grey[600],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
