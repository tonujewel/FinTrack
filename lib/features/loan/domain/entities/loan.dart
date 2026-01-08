import 'package:equatable/equatable.dart';
import '../../../../core/constants/constants.dart';

/// Loan domain entity
class Loan extends Equatable {
  final String id;
  final String contactId;
  final LoanType loanType;
  final double principalAmount;
  final double interestRate;
  final DateTime startDate;
  final DateTime? dueDate;
  final LoanStatus status;
  final String? note;
  final DateTime createdAt;
  final bool isDeleted;

  const Loan({
    required this.id,
    required this.contactId,
    required this.loanType,
    required this.principalAmount,
    required this.interestRate,
    required this.startDate,
    this.dueDate,
    required this.status,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        contactId,
        loanType,
        principalAmount,
        interestRate,
        startDate,
        dueDate,
        status,
        note,
        createdAt,
        isDeleted,
      ];
}

/// Loan transaction domain entity
class LoanTransaction extends Equatable {
  final String id;
  final String loanId;
  final String? fromAccountId;
  final String? toAccountId;
  final double amount;
  final DateTime date;
  final LoanTransactionType transactionType;
  final String? note;
  final DateTime createdAt;
  final bool isDeleted;

  const LoanTransaction({
    required this.id,
    required this.loanId,
    this.fromAccountId,
    this.toAccountId,
    required this.amount,
    required this.date,
    required this.transactionType,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        loanId,
        fromAccountId,
        toAccountId,
        amount,
        date,
        transactionType,
        note,
        createdAt,
        isDeleted,
      ];
}

/// Loan with derived balance
class LoanWithBalance extends Equatable {
  final Loan loan;
  final double totalRepaid;
  final double totalInterestPaid;
  final double remainingBalance;

  const LoanWithBalance({
    required this.loan,
    required this.totalRepaid,
    required this.totalInterestPaid,
    required this.remainingBalance,
  });

  @override
  List<Object?> get props => [
        loan,
        totalRepaid,
        totalInterestPaid,
        remainingBalance,
      ];
}
