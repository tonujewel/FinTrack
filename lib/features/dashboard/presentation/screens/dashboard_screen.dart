import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../account/presentation/providers/account_providers.dart';
import '../../../expense/presentation/providers/expense_providers.dart';
import '../../../budget/presentation/providers/budget_providers.dart';
import '../../../loan/presentation/providers/loan_providers.dart';
import '../../../../core/constants/constants.dart';

/// Enhanced dashboard screen with analytics and summaries
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsWithBalancesStreamProvider);
    final expensesAsync = ref.watch(expensesStreamProvider);
    final budgetsAsync = ref.watch(budgetsWithUsageStreamProvider);
    final loansAsync = ref.watch(loansWithBalancesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FinTrack Dashboard'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh is handled automatically by stream providers
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Welcome Section
            Text(
              'Overview',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            // Summary Cards
            accountsAsync.when(
              data: (accounts) {
                final totalBalance = accounts.fold<double>(
                  0,
                  (sum, acc) => sum + acc.currentBalance,
                );
                return _SummaryCard(
                  title: 'Total Balance',
                  value: '\$${totalBalance.toStringAsFixed(2)}',
                  icon: Icons.account_balance_wallet,
                  color: Colors.blue,
                  subtitle: '${accounts.length} accounts',
                  onTap: () => context.push('/accounts'),
                );
              },
              loading: () => const _LoadingCard(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),

            // Expenses This Month
            expensesAsync.when(
              data: (expenses) {
                final now = DateTime.now();
                final monthStart = DateTime(now.year, now.month, 1);
                final monthEnd = DateTime(now.year, now.month + 1, 0);

                final monthExpenses = expenses
                    .where((e) =>
                        e.date.isAfter(monthStart.subtract(const Duration(days: 1))) &&
                        e.date.isBefore(monthEnd.add(const Duration(days: 1))))
                    .toList();

                final totalExpenses = monthExpenses.fold<double>(
                  0,
                  (sum, exp) => sum + exp.amount,
                );

                return _SummaryCard(
                  title: 'This Month\'s Expenses',
                  value: '\$${totalExpenses.toStringAsFixed(2)}',
                  icon: Icons.receipt_long,
                  color: Colors.red,
                  subtitle: '${monthExpenses.length} transactions',
                  onTap: () => context.push('/expenses'),
                );
              },
              loading: () => const _LoadingCard(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),

            // Budget Status
            budgetsAsync.when(
              data: (budgets) {
                final overBudget = budgets.where((b) => b.isExceeded).length;
                final totalBudgets = budgets.length;

                return _SummaryCard(
                  title: 'Budget Status',
                  value: '$overBudget / $totalBudgets',
                  icon: Icons.pie_chart,
                  color: overBudget > 0 ? Colors.red : Colors.green,
                  subtitle: overBudget > 0 ? 'Over budget' : 'On track',
                  onTap: () => context.push('/budgets'),
                );
              },
              loading: () => const _LoadingCard(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 12),

            // Active Loans
            loansAsync.when(
              data: (loans) {
                final activeLoans = loans.where((l) => l.loan.status.name == 'active').toList();
                final totalOwed = activeLoans
                    .where((l) => l.loan.loanType == LoanType.taken)
                    .fold<double>(0, (sum, l) => sum + l.remainingBalance);
                final totalLent = activeLoans
                    .where((l) => l.loan.loanType == LoanType.given)
                    .fold<double>(0, (sum, l) => sum + l.remainingBalance);

                return Column(
                  children: [
                    _SummaryCard(
                      title: 'Money Lent',
                      value: '\$${totalLent.toStringAsFixed(2)}',
                      icon: Icons.arrow_upward,
                      color: Colors.green,
                      subtitle: '${activeLoans.where((l) => l.loan.loanType == LoanType.given).length} active loans',
                      onTap: () => context.push('/loans'),
                    ),
                    const SizedBox(height: 12),
                    _SummaryCard(
                      title: 'Money Owed',
                      value: '\$${totalOwed.toStringAsFixed(2)}',
                      icon: Icons.arrow_downward,
                      color: Colors.orange,
                      subtitle: '${activeLoans.where((l) => l.loan.loanType == LoanType.taken).length} active loans',
                      onTap: () => context.push('/loans'),
                    ),
                  ],
                );
              },
              loading: () => const _LoadingCard(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _QuickActionCard(
                  title: 'Add Expense',
                  icon: Icons.add_shopping_cart,
                  color: Colors.red,
                  onTap: () => context.push('/expenses/create'),
                ),
                _QuickActionCard(
                  title: 'Transfer',
                  icon: Icons.swap_horiz,
                  color: Colors.blue,
                  onTap: () => context.push('/accounts/transfer'),
                ),
                _QuickActionCard(
                  title: 'New Budget',
                  icon: Icons.add_chart,
                  color: Colors.purple,
                  onTap: () => context.push('/budgets/create'),
                ),
                _QuickActionCard(
                  title: 'New Project',
                  icon: Icons.add_business,
                  color: Colors.green,
                  onTap: () => context.push('/projects/create'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Feature Navigation
            Text(
              'All Features',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _FeatureCard(
                  title: 'Accounts',
                  icon: Icons.account_balance_wallet,
                  color: Colors.blue,
                  onTap: () => context.push('/accounts'),
                ),
                _FeatureCard(
                  title: 'Categories',
                  icon: Icons.category,
                  color: Colors.teal,
                  onTap: () => context.push('/categories'),
                ),
                _FeatureCard(
                  title: 'Contacts',
                  icon: Icons.contacts,
                  color: Colors.indigo,
                  onTap: () => context.push('/contacts'),
                ),
                _FeatureCard(
                  title: 'Projects',
                  icon: Icons.work,
                  color: Colors.green,
                  onTap: () => context.push('/projects'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Summary card widget
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[500],
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Loading card placeholder
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 100,
                    height: 12,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 150,
                    height: 20,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 80,
                    height: 10,
                    color: Colors.grey[300],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick action card widget
class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Feature card widget
class _FeatureCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
