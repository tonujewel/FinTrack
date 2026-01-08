import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasources/expense_local_data_source.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/create_expense.dart';

// ============================================================================
// Data Layer Providers
// ============================================================================

/// Provider for DatabaseHelper
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

/// Provider for Expense local data source
final expenseLocalDataSourceProvider = Provider<ExpenseLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return ExpenseLocalDataSource(databaseHelper);
});

// ============================================================================
// Repository Providers
// ============================================================================

/// Provider for UUID generator
final uuidProvider = Provider<Uuid>((ref) => const Uuid());

/// Provider for Expense repository
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final localDataSource = ref.watch(expenseLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return ExpenseRepositoryImpl(localDataSource, uuid);
});

// ============================================================================
// Use Case Providers
// ============================================================================

/// Provider for CreateExpense use case
final createExpenseUseCaseProvider = Provider<CreateExpense>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return CreateExpense(repository);
});

// ============================================================================
// Stream Providers
// ============================================================================

/// Stream provider for all expenses
final expensesStreamProvider = StreamProvider<List<Expense>>((ref) async* {
  final repository = ref.watch(expenseRepositoryProvider);
  await for (final result in repository.watchExpenses()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (expenses) => expenses,
    );
  }
});

/// Provider for expenses by category
final expensesByCategoryProvider = FutureProvider.family<List<Expense>, String>((ref, categoryId) async {
  final repository = ref.watch(expenseRepositoryProvider);
  final result = await repository.getExpensesByCategory(categoryId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (expenses) => expenses,
  );
});

/// Provider for expenses by account
final expensesByAccountProvider = FutureProvider.family<List<Expense>, String>((ref, accountId) async {
  final repository = ref.watch(expenseRepositoryProvider);
  final result = await repository.getExpensesByAccount(accountId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (expenses) => expenses,
  );
});

/// Provider for recurring expenses
final recurringExpensesProvider = FutureProvider<List<Expense>>((ref) async {
  final repository = ref.watch(expenseRepositoryProvider);
  final result = await repository.getRecurringExpenses();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (expenses) => expenses,
  );
});

/// Family provider for individual expense
final expenseProvider = FutureProvider.family<Expense, String>((ref, expenseId) async {
  final repository = ref.watch(expenseRepositoryProvider);
  final result = await repository.getExpenseById(expenseId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (expense) => expense,
  );
});

/// Provider for date range parameters
class DateRangeParams {
  final DateTime startDate;
  final DateTime endDate;

  DateRangeParams({required this.startDate, required this.endDate});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateRangeParams &&
          runtimeType == other.runtimeType &&
          startDate == other.startDate &&
          endDate == other.endDate;

  @override
  int get hashCode => startDate.hashCode ^ endDate.hashCode;
}

/// Provider for expenses by date range
final expensesByDateRangeProvider = FutureProvider.family<List<Expense>, DateRangeParams>((ref, params) async {
  final repository = ref.watch(expenseRepositoryProvider);
  final result = await repository.getExpensesByDateRange(
    startDate: params.startDate,
    endDate: params.endDate,
  );
  return result.fold(
    (failure) => throw Exception(failure.message),
    (expenses) => expenses,
  );
});
