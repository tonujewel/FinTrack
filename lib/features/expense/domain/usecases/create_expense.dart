import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/expense_repository.dart';

/// Use case for creating a new expense
class CreateExpense {
  final ExpenseRepository _repository;

  CreateExpense(this._repository);

  Future<Either<Failure, String>> call({
    required String categoryId,
    required String accountId,
    required double amount,
    required DateTime date,
    bool isRecurring = false,
    String? note,
  }) async {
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

    if (date.isAfter(DateTime.now())) {
      return const Left(ValidationFailure('Date cannot be in the future'));
    }

    // Delegate to repository
    return await _repository.createExpense(
      categoryId: categoryId,
      accountId: accountId,
      amount: amount,
      date: date,
      isRecurring: isRecurring,
      note: note,
    );
  }
}
