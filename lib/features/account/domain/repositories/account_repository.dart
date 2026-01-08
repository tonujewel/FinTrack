import 'package:dartz/dartz.dart';
import 'package:fin_track/core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../entities/account.dart';

/// Account repository interface
abstract class AccountRepository {
  /// Watch all accounts
  Stream<Either<Failure, List<Account>>> watchAccounts();

  /// Watch accounts with balances (derived)
  Stream<Either<Failure, List<AccountWithBalance>>> watchAccountsWithBalances();

  /// Get account by ID
  Future<Either<Failure, Account>> getAccountById(String id);

  /// Get account with balance (derived)
  Future<Either<Failure, AccountWithBalance>> getAccountWithBalance(String accountId);

  /// Create account
  Future<Either<Failure, String>> createAccount({
    required String name,
    required AccountType type,
    required String currency,
    required double openingBalance,
    String? note,
  });

  /// Create card account with details
  Future<Either<Failure, String>> createCardAccount({
    required String name,
    required String currency,
    required double openingBalance,
    required double creditLimit,
    required int billingCycleDay,
    required int dueDay,
    required double interestRate,
    String? note,
  });

  /// Update account
  Future<Either<Failure, void>> updateAccount(Account account);

  /// Soft delete account
  Future<Either<Failure, void>> deleteAccount(String id);

  /// Restore account
  Future<Either<Failure, void>> restoreAccount(String id);

  /// Transfer between accounts (transactional)
  /// Creates two ledger entries: debit from source, credit to destination
  Future<Either<Failure, String>> transferBetweenAccounts({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required DateTime date,
    String? note,
  });

  /// Calculate current balance (derived)
  Future<Either<Failure, double>> calculateBalance(String accountId);
}
