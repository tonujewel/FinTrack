import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/project_repository.dart';

/// Use case for adding a project expense
class AddProjectExpense {
  final ProjectRepository _repository;

  AddProjectExpense(this._repository);

  Future<Either<Failure, String>> call({
    required String projectId,
    required String categoryId,
    required String accountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    // Business validation
    if (projectId.trim().isEmpty) {
      return const Left(ValidationFailure('Project ID is required'));
    }

    if (categoryId.trim().isEmpty) {
      return const Left(ValidationFailure('Category ID is required'));
    }

    if (accountId.trim().isEmpty) {
      return const Left(ValidationFailure('Account ID is required'));
    }

    if (amount <= 0) {
      return const Left(ValidationFailure('Expense amount must be greater than zero'));
    }

    if (date.isAfter(DateTime.now())) {
      return const Left(ValidationFailure('Date cannot be in the future'));
    }

    // Delegate to repository
    return await _repository.addProjectExpense(
      projectId: projectId,
      categoryId: categoryId,
      accountId: accountId,
      amount: amount,
      date: date,
      note: note,
    );
  }
}
