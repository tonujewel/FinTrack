import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/expense_local_data_source.dart';
import '../models/expense_model.dart';

/// Expense repository implementation
class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseLocalDataSource _localDataSource;
  final Uuid _uuid;

  ExpenseRepositoryImpl(this._localDataSource, this._uuid);

  @override
  Stream<Either<Failure, List<Expense>>> watchExpenses() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllExpenses();
        yield Right(models.map((model) => model.toEntity()).toList());
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Expense>> getExpenseById(String id) async {
    try {
      final model = await _localDataSource.getExpenseById(id);
      if (model == null) {
        return const Left(DatabaseFailure('Expense not found'));
      }
      return Right(model.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getExpensesByCategory(String categoryId) async {
    try {
      final models = await _localDataSource.getExpensesByCategory(categoryId);
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getExpensesByAccount(String accountId) async {
    try {
      final models = await _localDataSource.getExpensesByAccount(accountId);
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getExpensesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final models = await _localDataSource.getExpensesByDateRange(
        startDate: startDate.toIso8601String(),
        endDate: endDate.toIso8601String(),
      );
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getRecurringExpenses() async {
    try {
      final models = await _localDataSource.getRecurringExpenses();
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createExpense({
    required String categoryId,
    required String accountId,
    required double amount,
    required DateTime date,
    bool isRecurring = false,
    String? note,
  }) async {
    try {
      // Validation
      if (categoryId.trim().isEmpty) {
        return const Left(ValidationFailure('Category is required'));
      }

      if (accountId.trim().isEmpty) {
        return const Left(ValidationFailure('Account is required'));
      }

      if (amount <= 0) {
        return const Left(ValidationFailure('Amount must be greater than zero'));
      }

      final expenseId = _uuid.v4();
      final now = DateTime.now();

      final expenseModel = ExpenseModel(
        id: expenseId,
        categoryId: categoryId.trim(),
        accountId: accountId.trim(),
        amount: amount,
        date: date.toIso8601String(),
        isRecurring: isRecurring ? 1 : 0,
        note: note?.trim(),
        createdAt: now.toIso8601String(),
        isDeleted: 0,
      );

      // Create transaction record for account balance tracking
      // TODO: Integrate with transaction ledger when implementing account balance updates
      // This will create a debit transaction in the general ledger

      // Insert expense
      await _localDataSource.insertExpense(expenseModel);

      return Right(expenseId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateExpense(Expense expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      await _localDataSource.updateExpense(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteExpense(String id) async {
    try {
      await _localDataSource.deleteExpense(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> restoreExpense(String id) async {
    try {
      await _localDataSource.restoreExpense(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> getTotalExpensesByCategory({
    required String categoryId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final total = await _localDataSource.getTotalExpensesByCategory(
        categoryId: categoryId,
        startDate: startDate.toIso8601String(),
        endDate: endDate.toIso8601String(),
      );
      return Right(total);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> getTotalExpensesByAccount({
    required String accountId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final total = await _localDataSource.getTotalExpensesByAccount(
        accountId: accountId,
        startDate: startDate.toIso8601String(),
        endDate: endDate.toIso8601String(),
      );
      return Right(total);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
