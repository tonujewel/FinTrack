import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/account/presentation/screens/account_list_screen.dart';
import '../../features/expense/presentation/screens/expense_list_screen.dart';
import '../../features/budget/presentation/screens/budget_list_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';

/// Provider for bottom navigation current index
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

/// Main scaffold with bottom navigation bar using Riverpod
class MainScaffold extends ConsumerWidget {
  final int currentIndex;

  const MainScaffold({
    super.key,
    required this.currentIndex,
  });

  void _onItemTapped(BuildContext context, WidgetRef ref, int index) {
    // Update the provider state
    ref.read(bottomNavIndexProvider.notifier).state = index;

    // Navigate to the corresponding route
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/accounts');
        break;
      case 2:
        context.go('/expenses');
        break;
      case 3:
        context.go('/budgets');
        break;
      case 4:
        context.go('/reports');
        break;
    }
  }

  Widget _getScreen(int index) {
    switch (index) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const AccountListScreen();
      case 2:
        return const ExpenseListScreen();
      case 3:
        return const BudgetListScreen();
      case 4:
        return const ReportsScreen();
      default:
        return const DashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the current index from provider
    final navIndex = ref.watch(bottomNavIndexProvider);

    // Use the currentIndex from route or the provider state
    final displayIndex = currentIndex;

    // Sync provider with route index if different
    if (navIndex != currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(bottomNavIndexProvider.notifier).state = currentIndex;
      });
    }

    return Scaffold(
      body: _getScreen(displayIndex),
      bottomNavigationBar: NavigationBar(
        selectedIndex: displayIndex,
        onDestinationSelected: (index) => _onItemTapped(context, ref, index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Accounts',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Expenses',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Budgets',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
