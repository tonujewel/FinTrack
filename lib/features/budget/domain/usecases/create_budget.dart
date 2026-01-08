import 'package:dartz/dartz.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../repositories/budget_repository.dart';

/// Use case for creating a new budget
class CreateBudget {
  final BudgetRepository _repository;

  CreateBudget(this._repository);

  Future<Either<Failure, String>> call({
    required String categoryId,
    required double limitAmount,
    required BudgetPeriod period,
    bool rolloverEnabled = false,
  }) async {
    // Validation
    if (categoryId.trim().isEmpty) {
      return const Left(ValidationFailure('Category is required'));
    }

    if (limitAmount <= 0) {
      return const Left(ValidationFailure('Budget limit must be greater than zero'));
    }

    // Check if budget already exists for this category
    final existingBudget = await _repository.getBudgetByCategory(categoryId);
    final hasExisting = existingBudget.fold(
      (failure) => false,
      (budget) => budget != null,
    );

    if (hasExisting) {
      return const Left(BusinessLogicFailure(
        'A budget already exists for this category',
      ));
    }

    // Delegate to repository
    return await _repository.createBudget(
      categoryId: categoryId,
      limitAmount: limitAmount,
      period: period,
      rolloverEnabled: rolloverEnabled,
    );
  }
}
