import 'package:dartz/dartz.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../entities/budget.dart';

/// Budget repository interface
abstract class BudgetRepository {
  /// Watch all budgets
  Stream<Either<Failure, List<Budget>>> watchBudgets();

  /// Get budget by ID
  Future<Either<Failure, Budget>> getBudgetById(String id);

  /// Get budget by category
  Future<Either<Failure, Budget?>> getBudgetByCategory(String categoryId);

  /// Get budget with usage (derived)
  Future<Either<Failure, BudgetWithUsage>> getBudgetWithUsage(String budgetId);

  /// Watch budgets with usage
  Stream<Either<Failure, List<BudgetWithUsage>>> watchBudgetsWithUsage();

  /// Create budget
  Future<Either<Failure, String>> createBudget({
    required String categoryId,
    required double limitAmount,
    required BudgetPeriod period,
    bool rolloverEnabled = false,
  });

  /// Update budget
  Future<Either<Failure, void>> updateBudget(Budget budget);

  /// Soft delete budget
  Future<Either<Failure, void>> deleteBudget(String id);

  /// Restore budget
  Future<Either<Failure, void>> restoreBudget(String id);

  /// Calculate budget usage for a period
  Future<Either<Failure, double>> calculateBudgetUsage({
    required String categoryId,
    required DateTime startDate,
    required DateTime endDate,
  });
}
