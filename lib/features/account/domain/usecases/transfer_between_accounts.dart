import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/account_repository.dart';

/// Use case for transferring money between accounts
/// This demonstrates a transactional operation affecting multiple accounts
class TransferBetweenAccounts {
  final AccountRepository _repository;

  TransferBetweenAccounts(this._repository);

  Future<Either<Failure, String>> call({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    // Validation
    if (fromAccountId.trim().isEmpty) {
      return const Left(ValidationFailure('Source account is required'));
    }

    if (toAccountId.trim().isEmpty) {
      return const Left(ValidationFailure('Destination account is required'));
    }

    if (fromAccountId == toAccountId) {
      return const Left(ValidationFailure('Cannot transfer to the same account'));
    }

    if (amount <= 0) {
      return const Left(ValidationFailure('Transfer amount must be greater than zero'));
    }

    if (date.isAfter(DateTime.now())) {
      return const Left(ValidationFailure('Date cannot be in the future'));
    }

    // Check if source account has sufficient balance
    final balanceResult = await _repository.calculateBalance(fromAccountId);

    return await balanceResult.fold(
      (failure) => Left(failure),
      (balance) async {
        if (balance < amount) {
          return const Left(BusinessLogicFailure('Insufficient balance in source account'));
        }

        // Perform transfer
        return await _repository.transferBetweenAccounts(
          fromAccountId: fromAccountId,
          toAccountId: toAccountId,
          amount: amount,
          date: date,
          note: note,
        );
      },
    );
  }
}
