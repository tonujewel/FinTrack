import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_data_source.dart';
import '../models/budget_model.dart';

/// Budget repository implementation
class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetLocalDataSource _localDataSource;
  final Uuid _uuid;

  BudgetRepositoryImpl(this._localDataSource, this._uuid);

  @override
  Stream<Either<Failure, List<Budget>>> watchBudgets() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllBudgets();
        yield Right(models.map((model) => model.toEntity()).toList());
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Budget>> getBudgetById(String id) async {
    try {
      final model = await _localDataSource.getBudgetById(id);
      if (model == null) {
        return const Left(DatabaseFailure('Budget not found'));
      }
      return Right(model.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Budget?>> getBudgetByCategory(String categoryId) async {
    try {
      final model = await _localDataSource.getBudgetByCategory(categoryId);
      return Right(model?.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, BudgetWithUsage>> getBudgetWithUsage(String budgetId) async {
    try {
      final model = await _localDataSource.getBudgetById(budgetId);
      if (model == null) {
        return const Left(DatabaseFailure('Budget not found'));
      }

      final budget = model.toEntity();
      final dateRange = _getDateRangeForPeriod(budget.period);

      final spent = await _localDataSource.calculateBudgetUsage(
        categoryId: budget.categoryId,
        startDate: dateRange.start.toIso8601String(),
        endDate: dateRange.end.toIso8601String(),
      );

      final remaining = budget.limitAmount - spent;
      final percentageUsed = budget.limitAmount > 0 ? (spent / budget.limitAmount) * 100 : 0.0;

      return Right(BudgetWithUsage(
        budget: budget,
        spent: spent,
        remaining: remaining,
        percentageUsed: percentageUsed,
      ));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<BudgetWithUsage>>> watchBudgetsWithUsage() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllBudgets();
        final budgetsWithUsage = <BudgetWithUsage>[];

        for (final model in models) {
          final budget = model.toEntity();
          final dateRange = _getDateRangeForPeriod(budget.period);

          final spent = await _localDataSource.calculateBudgetUsage(
            categoryId: budget.categoryId,
            startDate: dateRange.start.toIso8601String(),
            endDate: dateRange.end.toIso8601String(),
          );

          final remaining = budget.limitAmount - spent;
          final percentageUsed = budget.limitAmount > 0 ? (spent / budget.limitAmount) * 100 : 0.0;

          budgetsWithUsage.add(BudgetWithUsage(
            budget: budget,
            spent: spent,
            remaining: remaining,
            percentageUsed: percentageUsed,
          ));
        }

        yield Right(budgetsWithUsage);
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createBudget({
    required String categoryId,
    required double limitAmount,
    required BudgetPeriod period,
    bool rolloverEnabled = false,
  }) async {
    try {
      // Validation
      if (categoryId.trim().isEmpty) {
        return const Left(ValidationFailure('Category is required'));
      }

      if (limitAmount <= 0) {
        return const Left(ValidationFailure('Budget limit must be greater than zero'));
      }

      // Check for existing budget
      final existing = await _localDataSource.getBudgetByCategory(categoryId);
      if (existing != null) {
        return const Left(BusinessLogicFailure(
          'A budget already exists for this category',
        ));
      }

      final budgetId = _uuid.v4();
      final now = DateTime.now();

      final model = BudgetModel(
        id: budgetId,
        categoryId: categoryId.trim(),
        limitAmount: limitAmount,
        period: period.name,
        rolloverEnabled: rolloverEnabled ? 1 : 0,
        createdAt: now.toIso8601String(),
        isDeleted: 0,
      );

      await _localDataSource.insertBudget(model);
      return Right(budgetId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateBudget(Budget budget) async {
    try {
      final model = BudgetModel.fromEntity(budget);
      await _localDataSource.updateBudget(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteBudget(String id) async {
    try {
      await _localDataSource.deleteBudget(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> restoreBudget(String id) async {
    try {
      await _localDataSource.restoreBudget(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> calculateBudgetUsage({
    required String categoryId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final usage = await _localDataSource.calculateBudgetUsage(
        categoryId: categoryId,
        startDate: startDate.toIso8601String(),
        endDate: endDate.toIso8601String(),
      );
      return Right(usage);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  /// Helper method to get date range for a budget period
  ({DateTime start, DateTime end}) _getDateRangeForPeriod(BudgetPeriod period) {
    final now = DateTime.now();

    switch (period) {
      case BudgetPeriod.monthly:
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        return (start: start, end: end);

      case BudgetPeriod.yearly:
        final start = DateTime(now.year, 1, 1);
        final end = DateTime(now.year, 12, 31, 23, 59, 59);
        return (start: start, end: end);
    }
  }
}
