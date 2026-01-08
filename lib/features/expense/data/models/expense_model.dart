import '../../domain/entities/expense.dart';

/// Expense data model (maps to database table)
class ExpenseModel {
  final String id;
  final String categoryId;
  final String accountId;
  final double amount;
  final String date; // ISO 8601 string
  final int isRecurring; // SQLite boolean (0 or 1)
  final String? note;
  final String createdAt; // ISO 8601 string
  final int isDeleted; // SQLite boolean (0 or 1)

  const ExpenseModel({
    required this.id,
    required this.categoryId,
    required this.accountId,
    required this.amount,
    required this.date,
    required this.isRecurring,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  /// Convert from domain entity
  factory ExpenseModel.fromEntity(Expense entity) {
    return ExpenseModel(
      id: entity.id,
      categoryId: entity.categoryId,
      accountId: entity.accountId,
      amount: entity.amount,
      date: entity.date.toIso8601String(),
      isRecurring: entity.isRecurring ? 1 : 0,
      note: entity.note,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  /// Convert to domain entity
  Expense toEntity() {
    return Expense(
      id: id,
      categoryId: categoryId,
      accountId: accountId,
      amount: amount,
      date: DateTime.parse(date),
      isRecurring: isRecurring == 1,
      note: note,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  /// Convert from database map
  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as String,
      categoryId: map['category_id'] as String,
      accountId: map['account_id'] as String,
      amount: map['amount'] as double,
      date: map['date'] as String,
      isRecurring: map['is_recurring'] as int,
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'account_id': accountId,
      'amount': amount,
      'date': date,
      'is_recurring': isRecurring,
      'note': note,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}
