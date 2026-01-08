import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/account_repository.dart';

/// Use case for creating a card account with credit details
class CreateCardAccount {
  final AccountRepository _repository;

  CreateCardAccount(this._repository);

  Future<Either<Failure, String>> call({
    required String name,
    required String currency,
    required double openingBalance,
    required double creditLimit,
    required int billingCycleDay,
    required int dueDay,
    required double interestRate,
    String? note,
  }) async {
    // Validation
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Account name is required'));
    }

    if (currency.trim().isEmpty) {
      return const Left(ValidationFailure('Currency is required'));
    }

    if (creditLimit <= 0) {
      return const Left(ValidationFailure('Credit limit must be greater than zero'));
    }

    if (billingCycleDay < 1 || billingCycleDay > 31) {
      return const Left(ValidationFailure('Billing cycle day must be between 1 and 31'));
    }

    if (dueDay < 1 || dueDay > 31) {
      return const Left(ValidationFailure('Due day must be between 1 and 31'));
    }

    if (interestRate < 0) {
      return const Left(ValidationFailure('Interest rate cannot be negative'));
    }

    // Delegate to repository
    return await _repository.createCardAccount(
      name: name,
      currency: currency,
      openingBalance: openingBalance,
      creditLimit: creditLimit,
      billingCycleDay: billingCycleDay,
      dueDay: dueDay,
      interestRate: interestRate,
      note: note,
    );
  }
}
