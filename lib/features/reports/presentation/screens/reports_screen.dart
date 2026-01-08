import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../expense/presentation/providers/expense_providers.dart';
import '../../../budget/presentation/providers/budget_providers.dart';
import '../../../account/presentation/providers/account_providers.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesStreamProvider);
    final budgetsAsync = ref.watch(budgetsWithUsageStreamProvider);
    final accountsAsync = ref.watch(accountsWithBalancesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Expense Summary
          expensesAsync.when(
            data: (expenses) {
              final now = DateTime.now();
              final thisMonth = expenses.where((e) => e.date.year == now.year && e.date.month == now.month).toList();
              final lastMonth = expenses.where((e) {
                final lastMonthDate = DateTime(now.year, now.month - 1);
                return e.date.year == lastMonthDate.year && e.date.month == lastMonthDate.month;
              }).toList();

              final thisMonthTotal = thisMonth.fold<double>(0, (sum, e) => sum + e.amount);
              final lastMonthTotal = lastMonth.fold<double>(0, (sum, e) => sum + e.amount);
              final change = lastMonthTotal > 0 ? ((thisMonthTotal - lastMonthTotal) / lastMonthTotal) * 100 : 0.0;

              return _ReportCard(
                title: 'Expense Summary',
                children: [
                  _ReportRow('This Month', '\$${thisMonthTotal.toStringAsFixed(2)}'),
                  _ReportRow('Last Month', '\$${lastMonthTotal.toStringAsFixed(2)}'),
                  _ReportRow(
                    'Change',
                    '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
                    valueColor: change >= 0 ? Colors.red : Colors.green,
                  ),
                  _ReportRow('Total Transactions', '${expenses.length}'),
                ],
              );
            },
            loading: () => const _LoadingCard(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),

          // Budget Performance
          budgetsAsync.when(
            data: (budgets) {
              final onTrack = budgets.where((b) => !b.isExceeded).length;
              final overBudget = budgets.where((b) => b.isExceeded).length;
              final totalSpent = budgets.fold<double>(0, (sum, b) => sum + b.spent);
              final totalLimit = budgets.fold<double>(0, (sum, b) => sum + b.budget.limitAmount);

              return _ReportCard(
                title: 'Budget Performance',
                children: [
                  _ReportRow('Total Budgets', '${budgets.length}'),
                  _ReportRow('On Track', '$onTrack', valueColor: Colors.green),
                  _ReportRow('Over Budget', '$overBudget', valueColor: Colors.red),
                  _ReportRow('Total Spent', '\$${totalSpent.toStringAsFixed(2)}'),
                  _ReportRow('Total Limit', '\$${totalLimit.toStringAsFixed(2)}'),
                ],
              );
            },
            loading: () => const _LoadingCard(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),

          // Account Summary
          accountsAsync.when(
            data: (accounts) {
              final totalBalance = accounts.fold<double>(0, (sum, a) => sum + a.currentBalance);
              final positiveAccounts = accounts.where((a) => a.currentBalance > 0).length;
              final negativeAccounts = accounts.where((a) => a.currentBalance < 0).length;

              return _ReportCard(
                title: 'Account Summary',
                children: [
                  _ReportRow('Total Accounts', '${accounts.length}'),
                  _ReportRow(
                    'Total Balance',
                    '\$${totalBalance.toStringAsFixed(2)}',
                    valueColor: totalBalance >= 0 ? Colors.green : Colors.red,
                  ),
                  _ReportRow('Positive Balance', '$positiveAccounts'),
                  _ReportRow('Negative Balance', '$negativeAccounts'),
                ],
              );
            },
            loading: () => const _LoadingCard(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _ReportCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ReportRow(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
