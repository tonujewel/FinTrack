import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasources/account_local_data_source.dart';
import '../../data/repositories/account_repository_impl.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/usecases/create_account.dart';
import '../../domain/usecases/create_card_account.dart';
import '../../domain/usecases/transfer_between_accounts.dart';

// ============================================================================
// Data Layer Providers
// ============================================================================

/// Provider for DatabaseHelper
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

/// Provider for Account local data source
final accountLocalDataSourceProvider = Provider<AccountLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return AccountLocalDataSource(databaseHelper);
});

// ============================================================================
// Repository Providers
// ============================================================================

/// Provider for UUID generator
final uuidProvider = Provider<Uuid>((ref) => const Uuid());

/// Provider for Account repository
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  final localDataSource = ref.watch(accountLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return AccountRepositoryImpl(localDataSource, uuid);
});

// ============================================================================
// Use Case Providers
// ============================================================================

/// Provider for CreateAccount use case
final createAccountUseCaseProvider = Provider<CreateAccount>((ref) {
  final repository = ref.watch(accountRepositoryProvider);
  return CreateAccount(repository);
});

/// Provider for CreateCardAccount use case
final createCardAccountUseCaseProvider = Provider<CreateCardAccount>((ref) {
  final repository = ref.watch(accountRepositoryProvider);
  return CreateCardAccount(repository);
});

/// Provider for TransferBetweenAccounts use case
final transferBetweenAccountsUseCaseProvider = Provider<TransferBetweenAccounts>((ref) {
  final repository = ref.watch(accountRepositoryProvider);
  return TransferBetweenAccounts(repository);
});

// ============================================================================
// Stream Providers
// ============================================================================

/// Stream provider for all accounts
final accountsStreamProvider = StreamProvider<List<Account>>((ref) async* {
  final repository = ref.watch(accountRepositoryProvider);
  await for (final result in repository.watchAccounts()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (accounts) => accounts,
    );
  }
});

/// Stream provider for accounts with balances
final accountsWithBalancesStreamProvider = StreamProvider<List<AccountWithBalance>>((ref) async* {
  final repository = ref.watch(accountRepositoryProvider);
  await for (final result in repository.watchAccountsWithBalances()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (accountsWithBalances) => accountsWithBalances,
    );
  }
});

/// Family provider for individual account with balance
final accountWithBalanceProvider = FutureProvider.family<AccountWithBalance, String>((ref, accountId) async {
  final repository = ref.watch(accountRepositoryProvider);
  final result = await repository.getAccountWithBalance(accountId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (accountWithBalance) => accountWithBalance,
  );
});
