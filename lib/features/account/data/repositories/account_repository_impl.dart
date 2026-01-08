import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../datasources/account_local_data_source.dart';
import '../models/account_model.dart';
import '../../../transaction/data/models/transaction_model.dart';

/// Account repository implementation
class AccountRepositoryImpl implements AccountRepository {
  final AccountLocalDataSource _localDataSource;
  final Uuid _uuid;

  AccountRepositoryImpl(this._localDataSource, this._uuid);

  @override
  Stream<Either<Failure, List<Account>>> watchAccounts() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllAccounts();
        yield Right(models.map((model) => model.toEntity()).toList());
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<AccountWithBalance>>> watchAccountsWithBalances() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllAccounts();
        final accountsWithBalances = <AccountWithBalance>[];

        for (final model in models) {
          final balance = await _localDataSource.calculateBalance(model.id);
          CardDetail? cardDetail;

          // Get card detail if it's a card account
          if (model.type == AccountType.card.name) {
            final cardDetailModel = await _localDataSource.getCardDetailByAccountId(model.id);
            if (cardDetailModel != null) {
              cardDetail = cardDetailModel.toEntity();
            }
          }

          accountsWithBalances.add(AccountWithBalance(
            account: model.toEntity(),
            currentBalance: balance,
            cardDetail: cardDetail,
          ));
        }

        yield Right(accountsWithBalances);
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Account>> getAccountById(String id) async {
    try {
      final model = await _localDataSource.getAccountById(id);
      if (model == null) {
        return const Left(DatabaseFailure('Account not found'));
      }
      return Right(model.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AccountWithBalance>> getAccountWithBalance(String accountId) async {
    try {
      final model = await _localDataSource.getAccountById(accountId);
      if (model == null) {
        return const Left(DatabaseFailure('Account not found'));
      }

      final balance = await _localDataSource.calculateBalance(accountId);
      CardDetail? cardDetail;

      // Get card detail if it's a card account
      if (model.type == AccountType.card.name) {
        final cardDetailModel = await _localDataSource.getCardDetailByAccountId(accountId);
        if (cardDetailModel != null) {
          cardDetail = cardDetailModel.toEntity();
        }
      }

      return Right(AccountWithBalance(
        account: model.toEntity(),
        currentBalance: balance,
        cardDetail: cardDetail,
      ));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createAccount({
    required String name,
    required AccountType type,
    required String currency,
    required double openingBalance,
    String? note,
  }) async {
    try {
      // Validation
      if (name.trim().isEmpty) {
        return const Left(ValidationFailure('Account name is required'));
      }

      if (currency.trim().isEmpty) {
        return const Left(ValidationFailure('Currency is required'));
      }

      final accountId = _uuid.v4();
      final now = DateTime.now();

      final model = AccountModel(
        id: accountId,
        name: name.trim(),
        type: type.name,
        currency: currency.trim(),
        openingBalance: openingBalance,
        note: note?.trim(),
        isActive: 1,
        createdAt: now.toIso8601String(),
        isDeleted: 0,
      );

      await _localDataSource.insertAccount(model);
      return Right(accountId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createCardAccount({
    required String name,
    required String currency,
    required double openingBalance,
    required double creditLimit,
    required int billingCycleDay,
    required int dueDay,
    required double interestRate,
    String? note,
  }) async {
    try {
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

      final accountId = _uuid.v4();
      final cardDetailId = _uuid.v4();
      final now = DateTime.now();

      // Use transaction to ensure both inserts succeed or fail together
      await _localDataSource.executeTransaction((txn) async {
        // Insert account
        final accountModel = AccountModel(
          id: accountId,
          name: name.trim(),
          type: AccountType.card.name,
          currency: currency.trim(),
          openingBalance: openingBalance,
          note: note?.trim(),
          isActive: 1,
          createdAt: now.toIso8601String(),
          isDeleted: 0,
        );
        await txn.insert('accounts', accountModel.toMap());

        // Insert card detail
        final cardDetailModel = CardDetailModel(
          id: cardDetailId,
          accountId: accountId,
          creditLimit: creditLimit,
          billingCycleDay: billingCycleDay,
          dueDay: dueDay,
          interestRate: interestRate,
          createdAt: now.toIso8601String(),
        );
        await txn.insert('card_details', cardDetailModel.toMap());
      });

      return Right(accountId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateAccount(Account account) async {
    try {
      final model = AccountModel.fromEntity(account);
      await _localDataSource.updateAccount(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount(String id) async {
    try {
      await _localDataSource.deleteAccount(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> restoreAccount(String id) async {
    try {
      await _localDataSource.restoreAccount(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> transferBetweenAccounts({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      // Verify both accounts exist
      final fromAccount = await _localDataSource.getAccountById(fromAccountId);
      if (fromAccount == null) {
        return const Left(DatabaseFailure('Source account not found'));
      }

      final toAccount = await _localDataSource.getAccountById(toAccountId);
      if (toAccount == null) {
        return const Left(DatabaseFailure('Destination account not found'));
      }

      final transferId = _uuid.v4();

      // Use transaction to ensure both ledger entries are created atomically
      await _localDataSource.executeTransaction((txn) async {
        // Create debit transaction (money out from source account)
        final debitTransaction = TransactionModel(
          id: _uuid.v4(),
          type: TransactionType.transfer.name,
          accountId: fromAccountId,
          relatedAccountId: toAccountId,
          referenceId: transferId,
          amount: amount,
          date: date.toIso8601String(),
          note: note?.trim(),
          createdAt: DateTime.now().toIso8601String(),
          isDeleted: 0,
        );
        await txn.insert('transactions', debitTransaction.toMap());

        // Create credit transaction (money in to destination account)
        final creditTransaction = TransactionModel(
          id: _uuid.v4(),
          type: TransactionType.transfer.name,
          accountId: toAccountId,
          relatedAccountId: fromAccountId,
          referenceId: transferId,
          amount: amount,
          date: date.toIso8601String(),
          note: note?.trim(),
          createdAt: DateTime.now().toIso8601String(),
          isDeleted: 0,
        );
        await txn.insert('transactions', creditTransaction.toMap());
      });

      return Right(transferId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> calculateBalance(String accountId) async {
    try {
      final balance = await _localDataSource.calculateBalance(accountId);
      return Right(balance);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
