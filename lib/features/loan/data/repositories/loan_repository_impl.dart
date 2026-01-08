import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/loan.dart';
import '../../domain/repositories/loan_repository.dart';
import '../datasources/loan_local_data_source.dart';
import '../models/loan_model.dart';
import '../../../transaction/data/models/transaction_model.dart';

/// Loan repository implementation
class LoanRepositoryImpl implements LoanRepository {
  final LoanLocalDataSource _localDataSource;
  final Uuid _uuid;

  LoanRepositoryImpl(this._localDataSource, this._uuid);

  @override
  Stream<Either<Failure, List<Loan>>> watchLoans() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllLoans();
        yield Right(models.map((model) => model.toEntity()).toList());
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Loan>> getLoanById(String id) async {
    try {
      final model = await _localDataSource.getLoanById(id);
      if (model == null) {
        return const Left(DatabaseFailure('Loan not found'));
      }
      return Right(model.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LoanWithBalance>> getLoanWithBalance(String loanId) async {
    try {
      final model = await _localDataSource.getLoanById(loanId);
      if (model == null) {
        return const Left(DatabaseFailure('Loan not found'));
      }

      final totalRepaid = await _localDataSource.calculateTotalRepaid(loanId);
      final totalInterestPaid = await _localDataSource.calculateTotalInterestPaid(loanId);
      final remainingBalance = await _localDataSource.calculateRemainingBalance(loanId);

      return Right(LoanWithBalance(
        loan: model.toEntity(),
        totalRepaid: totalRepaid,
        totalInterestPaid: totalInterestPaid,
        remainingBalance: remainingBalance,
      ));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<LoanWithBalance>>> watchLoansWithBalances() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllLoans();
        final loansWithBalances = <LoanWithBalance>[];

        for (final model in models) {
          final totalRepaid = await _localDataSource.calculateTotalRepaid(model.id);
          final totalInterestPaid = await _localDataSource.calculateTotalInterestPaid(model.id);
          final remainingBalance = await _localDataSource.calculateRemainingBalance(model.id);

          loansWithBalances.add(LoanWithBalance(
            loan: model.toEntity(),
            totalRepaid: totalRepaid,
            totalInterestPaid: totalInterestPaid,
            remainingBalance: remainingBalance,
          ));
        }

        yield Right(loansWithBalances);
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createLoan({
    required String contactId,
    required LoanType loanType,
    required double principalAmount,
    required double interestRate,
    required DateTime startDate,
    DateTime? dueDate,
    String? note,
  }) async {
    try {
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

      final loanId = _uuid.v4();
      final now = DateTime.now();

      final model = LoanModel(
        id: loanId,
        contactId: contactId.trim(),
        loanType: loanType.name,
        principalAmount: principalAmount,
        interestRate: interestRate,
        startDate: startDate.toIso8601String(),
        dueDate: dueDate?.toIso8601String(),
        status: LoanStatus.active.name,
        note: note?.trim(),
        createdAt: now.toIso8601String(),
        isDeleted: 0,
      );

      await _localDataSource.insertLoan(model);
      return Right(loanId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> addLoanRepayment({
    required String loanId,
    required String accountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      // Validation
      if (amount <= 0) {
        return const Left(ValidationFailure('Repayment amount must be greater than zero'));
      }

      // Get loan to check remaining balance
      final loanModel = await _localDataSource.getLoanById(loanId);
      if (loanModel == null) {
        return const Left(DatabaseFailure('Loan not found'));
      }

      final remainingBalance = await _localDataSource.calculateRemainingBalance(loanId);

      // Prevent overpayment
      if (amount > remainingBalance) {
        return Left(BusinessLogicFailure(
          'Repayment amount (\$${amount.toStringAsFixed(2)}) exceeds remaining balance (\$${remainingBalance.toStringAsFixed(2)})',
        ));
      }

      final transactionId = _uuid.v4();
      final now = DateTime.now();
      final loan = loanModel.toEntity();

      // Use transaction to ensure both inserts succeed or fail together
      await _localDataSource.executeTransaction((txn) async {
        // Insert loan transaction
        final loanTransaction = LoanTransactionModel(
          id: transactionId,
          loanId: loanId,
          fromAccountId: loan.loanType == LoanType.taken ? accountId : null,
          toAccountId: loan.loanType == LoanType.given ? accountId : null,
          amount: amount,
          date: date.toIso8601String(),
          transactionType: LoanTransactionType.repayment.name,
          note: note?.trim(),
          createdAt: now.toIso8601String(),
          isDeleted: 0,
        );
        await txn.insert('loan_transactions', loanTransaction.toMap());

        // Insert general ledger transaction
        // For loan given: money comes in (credit to account)
        // For loan taken: money goes out (debit from account)
        final generalTransaction = TransactionModel(
          id: _uuid.v4(),
          type: TransactionType.loan.name,
          accountId: accountId,
          relatedAccountId: null,
          referenceId: transactionId,
          amount: amount,
          date: date.toIso8601String(),
          note: note?.trim(),
          createdAt: now.toIso8601String(),
          isDeleted: 0,
        );
        await txn.insert('transactions', generalTransaction.toMap());

        // Check if loan should be closed
        final newRemainingBalance = remainingBalance - amount;
        if (newRemainingBalance <= 0.01) {
          // Allow for floating point precision
          await txn.update(
            'loans',
            {'status': LoanStatus.closed.name},
            where: 'id = ?',
            whereArgs: [loanId],
          );
        }
      });

      return Right(transactionId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> addInterestPayment({
    required String loanId,
    required String accountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      // Validation
      if (amount <= 0) {
        return const Left(ValidationFailure('Interest amount must be greater than zero'));
      }

      // Get loan
      final loanModel = await _localDataSource.getLoanById(loanId);
      if (loanModel == null) {
        return const Left(DatabaseFailure('Loan not found'));
      }

      final transactionId = _uuid.v4();
      final now = DateTime.now();
      final loan = loanModel.toEntity();

      // Use transaction to ensure both inserts succeed or fail together
      await _localDataSource.executeTransaction((txn) async {
        // Insert loan transaction
        final loanTransaction = LoanTransactionModel(
          id: transactionId,
          loanId: loanId,
          fromAccountId: loan.loanType == LoanType.taken ? accountId : null,
          toAccountId: loan.loanType == LoanType.given ? accountId : null,
          amount: amount,
          date: date.toIso8601String(),
          transactionType: LoanTransactionType.interest.name,
          note: note?.trim(),
          createdAt: now.toIso8601String(),
          isDeleted: 0,
        );
        await txn.insert('loan_transactions', loanTransaction.toMap());

        // Insert general ledger transaction
        final generalTransaction = TransactionModel(
          id: _uuid.v4(),
          type: TransactionType.loan.name,
          accountId: accountId,
          relatedAccountId: null,
          referenceId: transactionId,
          amount: amount,
          date: date.toIso8601String(),
          note: note?.trim(),
          createdAt: now.toIso8601String(),
          isDeleted: 0,
        );
        await txn.insert('transactions', generalTransaction.toMap());
      });

      return Right(transactionId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> closeLoan(String loanId) async {
    try {
      final loanModel = await _localDataSource.getLoanById(loanId);
      if (loanModel == null) {
        return const Left(DatabaseFailure('Loan not found'));
      }

      final updatedLoan = LoanModel(
        id: loanModel.id,
        contactId: loanModel.contactId,
        loanType: loanModel.loanType,
        principalAmount: loanModel.principalAmount,
        interestRate: loanModel.interestRate,
        startDate: loanModel.startDate,
        dueDate: loanModel.dueDate,
        status: LoanStatus.closed.name,
        note: loanModel.note,
        createdAt: loanModel.createdAt,
        isDeleted: loanModel.isDeleted,
      );

      await _localDataSource.updateLoan(updatedLoan);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLoan(String id) async {
    try {
      await _localDataSource.deleteLoan(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> restoreLoan(String id) async {
    try {
      await _localDataSource.restoreLoan(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<LoanTransaction>>> getLoanTransactions(String loanId) async {
    try {
      final models = await _localDataSource.getLoanTransactions(loanId);
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> calculateRemainingBalance(String loanId) async {
    try {
      final balance = await _localDataSource.calculateRemainingBalance(loanId);
      return Right(balance);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
