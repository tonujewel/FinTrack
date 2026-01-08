import 'package:dartz/dartz.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../repositories/loan_repository.dart';

/// Use case for creating a new loan
class CreateLoan {
  final LoanRepository _repository;

  CreateLoan(this._repository);

  Future<Either<Failure, String>> call({
    required String contactId,
    required LoanType loanType,
    required double principalAmount,
    required double interestRate,
    required DateTime startDate,
    DateTime? dueDate,
    String? note,
  }) async {
    // Validation
    if (contactId.trim().isEmpty) {
      return const Left(ValidationFailure('Contact is required'));
    }

    if (principalAmount <= 0) {
      return const Left(ValidationFailure('Principal amount must be greater than zero'));
    }

    if (interestRate < 0) {
      return const Left(ValidationFailure('Interest rate cannot be negative'));
    }

    if (dueDate != null && dueDate.isBefore(startDate)) {
      return const Left(ValidationFailure('Due date cannot be before start date'));
    }

    // Delegate to repository
    return await _repository.createLoan(
      contactId: contactId,
      loanType: loanType,
      principalAmount: principalAmount,
      interestRate: interestRate,
      startDate: startDate,
      dueDate: dueDate,
      note: note,
    );
  }
}
