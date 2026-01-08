import 'package:dartz/dartz.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../repositories/account_repository.dart';

/// Use case for creating a new account
class CreateAccount {
  final AccountRepository _repository;

  CreateAccount(this._repository);

  Future<Either<Failure, String>> call({
    required String name,
    required AccountType type,
    required String currency,
    required double openingBalance,
    String? note,
  }) async {
    // Validation
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Account name is required'));
    }

    if (currency.trim().isEmpty) {
      return const Left(ValidationFailure('Currency is required'));
    }

    // Delegate to repository
    return await _repository.createAccount(
      name: name,
      type: type,
      currency: currency,
      openingBalance: openingBalance,
      note: note,
    );
  }
}
