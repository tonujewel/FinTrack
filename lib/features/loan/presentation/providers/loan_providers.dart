import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasources/loan_local_data_source.dart';
import '../../data/repositories/loan_repository_impl.dart';
import '../../domain/entities/loan.dart';
import '../../domain/repositories/loan_repository.dart';
import '../../domain/usecases/create_loan.dart';
import '../../domain/usecases/add_loan_repayment.dart';
import '../../domain/usecases/add_interest_payment.dart';

// ============================================================================
// Data Layer Providers
// ============================================================================

/// Provider for DatabaseHelper
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

/// Provider for Loan local data source
final loanLocalDataSourceProvider = Provider<LoanLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return LoanLocalDataSource(databaseHelper);
});

// ============================================================================
// Repository Providers
// ============================================================================

/// Provider for UUID generator
final uuidProvider = Provider<Uuid>((ref) => const Uuid());

/// Provider for Loan repository
final loanRepositoryProvider = Provider<LoanRepository>((ref) {
  final localDataSource = ref.watch(loanLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return LoanRepositoryImpl(localDataSource, uuid);
});

// ============================================================================
// Use Case Providers
// ============================================================================

/// Provider for CreateLoan use case
final createLoanUseCaseProvider = Provider<CreateLoan>((ref) {
  final repository = ref.watch(loanRepositoryProvider);
  return CreateLoan(repository);
});

/// Provider for AddLoanRepayment use case
final addLoanRepaymentUseCaseProvider = Provider<AddLoanRepayment>((ref) {
  final repository = ref.watch(loanRepositoryProvider);
  return AddLoanRepayment(repository);
});

/// Provider for AddInterestPayment use case
final addInterestPaymentUseCaseProvider = Provider<AddInterestPayment>((ref) {
  final repository = ref.watch(loanRepositoryProvider);
  return AddInterestPayment(repository);
});

// ============================================================================
// Stream Providers
// ============================================================================

/// Stream provider for all loans
final loansStreamProvider = StreamProvider<List<Loan>>((ref) async* {
  final repository = ref.watch(loanRepositoryProvider);
  await for (final result in repository.watchLoans()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (loans) => loans,
    );
  }
});

/// Stream provider for loans with balances
final loansWithBalancesStreamProvider = StreamProvider<List<LoanWithBalance>>((ref) async* {
  final repository = ref.watch(loanRepositoryProvider);
  await for (final result in repository.watchLoansWithBalances()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (loansWithBalances) => loansWithBalances,
    );
  }
});

/// Family provider for individual loan with balance
final loanWithBalanceProvider = FutureProvider.family<LoanWithBalance, String>((ref, loanId) async {
  final repository = ref.watch(loanRepositoryProvider);
  final result = await repository.getLoanWithBalance(loanId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (loanWithBalance) => loanWithBalance,
  );
});

/// Family provider for loan transactions
final loanTransactionsProvider = FutureProvider.family<List<LoanTransaction>, String>((ref, loanId) async {
  final repository = ref.watch(loanRepositoryProvider);
  final result = await repository.getLoanTransactions(loanId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (transactions) => transactions,
  );
});
