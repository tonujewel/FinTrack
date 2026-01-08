import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/loan_repository.dart';

/// Use case for adding a loan repayment
/// Prevents overpayment and automatically closes loan when fully repaid
class AddLoanRepayment {
  final LoanRepository _repository;

  AddLoanRepayment(this._repository);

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
      return const Left(ValidationFailure('Repayment amount must be greater than zero'));
    }

    if (date.isAfter(DateTime.now())) {
      return const Left(ValidationFailure('Date cannot be in the future'));
    }

    // Delegate to repository (which will check for overpayment)
    return await _repository.addLoanRepayment(
      loanId: loanId,
      accountId: accountId,
      amount: amount,
      date: date,
      note: note,
    );
  }
}
