import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/expense.dart';

/// Expense repository interface
abstract class ExpenseRepository {
  /// Watch all expenses
  Stream<Either<Failure, List<Expense>>> watchExpenses();

  /// Get expense by ID
  Future<Either<Failure, Expense>> getExpenseById(String id);

  /// Get expenses by category
  Future<Either<Failure, List<Expense>>> getExpensesByCategory(String categoryId);

  /// Get expenses by account
  Future<Either<Failure, List<Expense>>> getExpensesByAccount(String accountId);

  /// Get expenses by date range
  Future<Either<Failure, List<Expense>>> getExpensesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Get recurring expenses
  Future<Either<Failure, List<Expense>>> getRecurringExpenses();

  /// Create expense
  Future<Either<Failure, String>> createExpense({
    required String categoryId,
    required String accountId,
    required double amount,
    required DateTime date,
    bool isRecurring = false,
    String? note,
  });

  /// Update expense
  Future<Either<Failure, void>> updateExpense(Expense expense);

  /// Soft delete expense
  Future<Either<Failure, void>> deleteExpense(String id);

  /// Restore expense
  Future<Either<Failure, void>> restoreExpense(String id);

  /// Get total expenses for a category in a date range
  Future<Either<Failure, double>> getTotalExpensesByCategory({
    required String categoryId,
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Get total expenses for an account in a date range
  Future<Either<Failure, double>> getTotalExpensesByAccount({
    required String accountId,
    required DateTime startDate,
    required DateTime endDate,
  });
}
