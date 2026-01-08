import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../budget/presentation/providers/budget_providers.dart';
import '../../../loan/presentation/providers/loan_providers.dart';
import '../../../../core/constants/constants.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(budgetsWithUsageStreamProvider);
    final loansAsync = ref.watch(loansWithBalancesStreamProvider);

    final notifications = <Map<String, dynamic>>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: budgetsAsync.when(
        data: (budgets) {
          return loansAsync.when(
            data: (loans) {
              // Budget notifications
              for (final budget in budgets) {
                if (budget.isExceeded) {
                  notifications.add({
                    'type': 'budget_exceeded',
                    'title': 'Budget Exceeded',
                    'message': 'You have exceeded your budget',
                    'icon': Icons.warning,
                    'color': Colors.red,
                    'time': DateTime.now(),
                  });
                } else if (budget.percentageUsed >= 90) {
                  notifications.add({
                    'type': 'budget_warning',
                    'title': 'Budget Warning',
                    'message':
                        'You are approaching your budget limit (${budget.percentageUsed.toStringAsFixed(0)}% used)',
                    'icon': Icons.warning_amber,
                    'color': Colors.orange,
                    'time': DateTime.now(),
                  });
                }
              }

              // Loan notifications
              for (final loan in loans) {
                if (loan.loan.status == LoanStatus.active && loan.loan.dueDate != null) {
                  final daysUntilDue = loan.loan.dueDate!.difference(DateTime.now()).inDays;
                  if (daysUntilDue <= 7 && daysUntilDue >= 0) {
                    notifications.add({
                      'type': 'loan_due',
                      'title': 'Loan Due Soon',
                      'message': 'Loan payment due in $daysUntilDue days',
                      'icon': Icons.schedule,
                      'color': Colors.orange,
                      'time': DateTime.now(),
                    });
                  } else if (daysUntilDue < 0) {
                    notifications.add({
                      'type': 'loan_overdue',
                      'title': 'Loan Overdue',
                      'message': 'Loan payment is ${-daysUntilDue} days overdue',
                      'icon': Icons.error,
                      'color': Colors.red,
                      'time': DateTime.now(),
                    });
                  }
                }
              }

              if (notifications.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No notifications', style: TextStyle(fontSize: 18, color: Colors.grey)),
                      SizedBox(height: 8),
                      Text('You\'re all caught up!', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (notification['color'] as Color).withOpacity(0.2),
                        child: Icon(
                          notification['icon'] as IconData,
                          color: notification['color'] as Color,
                        ),
                      ),
                      title: Text(
                        notification['title'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(notification['message'] as String),
                      trailing: Text(
                        _formatTime(notification['time'] as DateTime),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('Error loading notifications')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error loading notifications')),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
