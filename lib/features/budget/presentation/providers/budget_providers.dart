import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasources/budget_local_data_source.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../domain/usecases/create_budget.dart';

// ============================================================================
// Data Layer Providers
// ============================================================================

/// Provider for DatabaseHelper
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

/// Provider for Budget local data source
final budgetLocalDataSourceProvider = Provider<BudgetLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return BudgetLocalDataSource(databaseHelper);
});

// ============================================================================
// Repository Providers
// ============================================================================

/// Provider for UUID generator
final uuidProvider = Provider<Uuid>((ref) => const Uuid());

/// Provider for Budget repository
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  final localDataSource = ref.watch(budgetLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return BudgetRepositoryImpl(localDataSource, uuid);
});

// ============================================================================
// Use Case Providers
// ============================================================================

/// Provider for CreateBudget use case
final createBudgetUseCaseProvider = Provider<CreateBudget>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return CreateBudget(repository);
});

// ============================================================================
// Stream Providers
// ============================================================================

/// Stream provider for all budgets
final budgetsStreamProvider = StreamProvider<List<Budget>>((ref) async* {
  final repository = ref.watch(budgetRepositoryProvider);
  await for (final result in repository.watchBudgets()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (budgets) => budgets,
    );
  }
});

/// Stream provider for budgets with usage
final budgetsWithUsageStreamProvider = StreamProvider<List<BudgetWithUsage>>((ref) async* {
  final repository = ref.watch(budgetRepositoryProvider);
  await for (final result in repository.watchBudgetsWithUsage()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (budgetsWithUsage) => budgetsWithUsage,
    );
  }
});

/// Family provider for individual budget
final budgetProvider = FutureProvider.family<Budget, String>((ref, budgetId) async {
  final repository = ref.watch(budgetRepositoryProvider);
  final result = await repository.getBudgetById(budgetId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (budget) => budget,
  );
});

/// Family provider for budget with usage
final budgetWithUsageProvider = FutureProvider.family<BudgetWithUsage, String>((ref, budgetId) async {
  final repository = ref.watch(budgetRepositoryProvider);
  final result = await repository.getBudgetWithUsage(budgetId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (budgetWithUsage) => budgetWithUsage,
  );
});

/// Family provider for budget by category
final budgetByCategoryProvider = FutureProvider.family<Budget?, String>((ref, categoryId) async {
  final repository = ref.watch(budgetRepositoryProvider);
  final result = await repository.getBudgetByCategory(categoryId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (budget) => budget,
  );
});
