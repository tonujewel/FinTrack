import '../../domain/entities/loan.dart';
import '../../../../core/constants/constants.dart';

/// Loan data model (maps to database table)
class LoanModel {
  final String id;
  final String contactId;
  final String loanType; // Stored as string in DB
  final double principalAmount;
  final double interestRate;
  final String startDate; // ISO 8601 string
  final String? dueDate; // ISO 8601 string
  final String status; // Stored as string in DB
  final String? note;
  final String createdAt; // ISO 8601 string
  final int isDeleted; // SQLite boolean (0 or 1)

  const LoanModel({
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

  /// Convert from domain entity
  factory LoanModel.fromEntity(Loan entity) {
    return LoanModel(
      id: entity.id,
      contactId: entity.contactId,
      loanType: entity.loanType.name,
      principalAmount: entity.principalAmount,
      interestRate: entity.interestRate,
      startDate: entity.startDate.toIso8601String(),
      dueDate: entity.dueDate?.toIso8601String(),
      status: entity.status.name,
      note: entity.note,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  /// Convert to domain entity
  Loan toEntity() {
    return Loan(
      id: id,
      contactId: contactId,
      loanType: LoanType.values.firstWhere(
        (e) => e.name == loanType,
        orElse: () => LoanType.given,
      ),
      principalAmount: principalAmount,
      interestRate: interestRate,
      startDate: DateTime.parse(startDate),
      dueDate: dueDate != null ? DateTime.parse(dueDate!) : null,
      status: LoanStatus.values.firstWhere(
        (e) => e.name == status,
        orElse: () => LoanStatus.active,
      ),
      note: note,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  /// Convert from database map
  factory LoanModel.fromMap(Map<String, dynamic> map) {
    return LoanModel(
      id: map['id'] as String,
      contactId: map['contact_id'] as String,
      loanType: map['loan_type'] as String,
      principalAmount: map['principal_amount'] as double,
      interestRate: map['interest_rate'] as double,
      startDate: map['start_date'] as String,
      dueDate: map['due_date'] as String?,
      status: map['status'] as String,
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'contact_id': contactId,
      'loan_type': loanType,
      'principal_amount': principalAmount,
      'interest_rate': interestRate,
      'start_date': startDate,
      'due_date': dueDate,
      'status': status,
      'note': note,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}

/// Loan transaction data model
class LoanTransactionModel {
  final String id;
  final String loanId;
  final String? fromAccountId;
  final String? toAccountId;
  final double amount;
  final String date; // ISO 8601 string
  final String transactionType; // Stored as string in DB
  final String? note;
  final String createdAt; // ISO 8601 string
  final int isDeleted; // SQLite boolean (0 or 1)

  const LoanTransactionModel({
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

  /// Convert from domain entity
  factory LoanTransactionModel.fromEntity(LoanTransaction entity) {
    return LoanTransactionModel(
      id: entity.id,
      loanId: entity.loanId,
      fromAccountId: entity.fromAccountId,
      toAccountId: entity.toAccountId,
      amount: entity.amount,
      date: entity.date.toIso8601String(),
      transactionType: entity.transactionType.name,
      note: entity.note,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  /// Convert to domain entity
  LoanTransaction toEntity() {
    return LoanTransaction(
      id: id,
      loanId: loanId,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      date: DateTime.parse(date),
      transactionType: LoanTransactionType.values.firstWhere(
        (e) => e.name == transactionType,
        orElse: () => LoanTransactionType.repayment,
      ),
      note: note,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  /// Convert from database map
  factory LoanTransactionModel.fromMap(Map<String, dynamic> map) {
    return LoanTransactionModel(
      id: map['id'] as String,
      loanId: map['loan_id'] as String,
      fromAccountId: map['from_account_id'] as String?,
      toAccountId: map['to_account_id'] as String?,
      amount: map['amount'] as double,
      date: map['date'] as String,
      transactionType: map['transaction_type'] as String,
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'loan_id': loanId,
      'from_account_id': fromAccountId,
      'to_account_id': toAccountId,
      'amount': amount,
      'date': date,
      'transaction_type': transactionType,
      'note': note,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}
