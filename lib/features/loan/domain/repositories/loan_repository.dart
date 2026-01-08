import 'package:dartz/dartz.dart';
import 'package:fin_track/core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../entities/loan.dart';

/// Loan repository interface
abstract class LoanRepository {
  /// Watch all loans
  Stream<Either<Failure, List<Loan>>> watchLoans();

  /// Get loan by ID
  Future<Either<Failure, Loan>> getLoanById(String id);

  /// Get loan with balance (derived)
  Future<Either<Failure, LoanWithBalance>> getLoanWithBalance(String loanId);

  /// Watch loans with balances
  Stream<Either<Failure, List<LoanWithBalance>>> watchLoansWithBalances();

  /// Create loan
  Future<Either<Failure, String>> createLoan({
    required String contactId,
    required LoanType loanType,
    required double principalAmount,
    required double interestRate,
    required DateTime startDate,
    DateTime? dueDate,
    String? note,
  });

  /// Add loan repayment (transactional)
  /// For loan given: money comes from contact to our account
  /// For loan taken: money goes from our account to contact
  Future<Either<Failure, String>> addLoanRepayment({
    required String loanId,
    required String accountId,
    required double amount,
    required DateTime date,
    String? note,
  });

  /// Add interest payment (transactional)
  Future<Either<Failure, String>> addInterestPayment({
    required String loanId,
    required String accountId,
    required double amount,
    required DateTime date,
    String? note,
  });

  /// Close loan
  Future<Either<Failure, void>> closeLoan(String loanId);

  /// Soft delete loan
  Future<Either<Failure, void>> deleteLoan(String id);

  /// Restore loan
  Future<Either<Failure, void>> restoreLoan(String id);

  /// Get loan transactions
  Future<Either<Failure, List<LoanTransaction>>> getLoanTransactions(String loanId);

  /// Calculate remaining balance (derived)
  Future<Either<Failure, double>> calculateRemainingBalance(String loanId);
}
