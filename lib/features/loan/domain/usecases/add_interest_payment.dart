import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/loan_repository.dart';

/// Use case for adding an interest payment on a loan
class AddInterestPayment {
  final LoanRepository _repository;

  AddInterestPayment(this._repository);

  Future<Either<Failure, String>> call({
    required String loanId,
    required String accountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    // Validation
    if (loanId.trim().isEmpty) {
      return const Left(ValidationFailure('Loan is required'));
    }

    if (accountId.trim().isEmpty) {
      return const Left(ValidationFailure('Account is required'));
    }

    if (amount <= 0) {
      return const Left(ValidationFailure('Interest amount must be greater than zero'));
    }

    if (date.isAfter(DateTime.now())) {
      return const Left(ValidationFailure('Date cannot be in the future'));
    }

    // Delegate to repository
    return await _repository.addInterestPayment(
      loanId: loanId,
      accountId: accountId,
      amount: amount,
      date: date,
      note: note,
    );
  }
}
