import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/main_scaffold.dart';

import '../../features/project/presentation/screens/project_list_screen.dart';

import '../../features/account/presentation/screens/create_account_screen.dart';
import '../../features/account/presentation/screens/transfer_screen.dart';

import '../../features/expense/presentation/screens/create_expense_screen.dart';
import '../../features/loan/presentation/screens/loan_list_screen.dart';
import '../../features/loan/presentation/screens/create_loan_screen.dart';

import '../../features/budget/presentation/screens/create_budget_screen.dart';
import '../../features/category/presentation/screens/category_list_screen.dart';
import '../../features/category/presentation/screens/create_category_screen.dart';
import '../../features/contact/presentation/screens/contact_list_screen.dart';
import '../../features/contact/presentation/screens/create_contact_screen.dart';
import '../../features/client/presentation/screens/client_list_screen.dart';
import '../../features/client/presentation/screens/create_client_screen.dart';

import '../../features/notifications/presentation/screens/notifications_screen.dart';

/// Application router configuration using go_router
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: true,
  routes: [
    // Dashboard (with bottom nav)
    GoRoute(
      path: '/',
      name: 'dashboard',
      builder: (context, state) => const MainScaffold(currentIndex: 0),
    ),

    // Projects
    GoRoute(
      path: '/projects',
      name: 'projects',
      builder: (context, state) => const ProjectListScreen(),
    ),

    // Accounts (with bottom nav)
    GoRoute(
      path: '/accounts',
      name: 'accounts',
      builder: (context, state) => const MainScaffold(currentIndex: 1),
      routes: [
        GoRoute(
          path: 'create',
          name: 'create-account',
          builder: (context, state) => const CreateAccountScreen(),
        ),
        GoRoute(
          path: 'transfer',
          name: 'transfer',
          builder: (context, state) => const TransferScreen(),
        ),
      ],
    ),

    // Expenses (with bottom nav)
    GoRoute(
      path: '/expenses',
      name: 'expenses',
      builder: (context, state) => const MainScaffold(currentIndex: 2),
      routes: [
        GoRoute(
          path: 'create',
          name: 'create-expense',
          builder: (context, state) => const CreateExpenseScreen(),
        ),
      ],
    ),

    // Loans
    GoRoute(
      path: '/loans',
      name: 'loans',
      builder: (context, state) => const LoanListScreen(),
      routes: [
        GoRoute(
          path: 'create',
          name: 'create-loan',
          builder: (context, state) => const CreateLoanScreen(),
        ),
      ],
    ),

    // Budgets (with bottom nav)
    GoRoute(
      path: '/budgets',
      name: 'budgets',
      builder: (context, state) => const MainScaffold(currentIndex: 3),
      routes: [
        GoRoute(
          path: 'create',
          name: 'create-budget',
          builder: (context, state) => const CreateBudgetScreen(),
        ),
      ],
    ),

    // Categories
    GoRoute(
      path: '/categories',
      name: 'categories',
      builder: (context, state) => const CategoryListScreen(),
      routes: [
        GoRoute(
          path: 'create',
          name: 'create-category',
          builder: (context, state) => const CreateCategoryScreen(),
        ),
      ],
    ),

    // Contacts
    GoRoute(
      path: '/contacts',
      name: 'contacts',
      builder: (context, state) => const ContactListScreen(),
      routes: [
        GoRoute(
          path: 'create',
          name: 'create-contact',
          builder: (context, state) => const CreateContactScreen(),
        ),
      ],
    ),

    // Clients
    GoRoute(
      path: '/clients',
      name: 'clients',
      builder: (context, state) => const ClientListScreen(),
      routes: [
        GoRoute(
          path: 'create',
          name: 'create-client',
          builder: (context, state) => const CreateClientScreen(),
        ),
      ],
    ),

    // Reports (with bottom nav)
    GoRoute(
      path: '/reports',
      name: 'reports',
      builder: (context, state) => const MainScaffold(currentIndex: 4),
    ),

    // Notifications
    GoRoute(
      path: '/notifications',
      name: 'notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(
      title: const Text('Error'),
    ),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            'Page not found',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            state.uri.toString(),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.home),
            label: const Text('Go to Dashboard'),
          ),
        ],
      ),
    ),
  ),
);
