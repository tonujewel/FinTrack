import '../../domain/entities/transaction.dart';
import '../../../../core/constants/constants.dart';

/// Transaction data model
class TransactionModel {
  final String id;
  final String type;
  final String accountId;
  final String? relatedAccountId;
  final String? referenceId;
  final double amount;
  final String date;
  final String? note;
  final String createdAt;
  final int isDeleted;

  TransactionModel({
    required this.id,
    required this.type,
    required this.accountId,
    this.relatedAccountId,
    this.referenceId,
    required this.amount,
    required this.date,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  factory TransactionModel.fromEntity(Transaction entity) {
    return TransactionModel(
      id: entity.id,
      type: entity.type.toJson(),
      accountId: entity.accountId,
      relatedAccountId: entity.relatedAccountId,
      referenceId: entity.referenceId,
      amount: entity.amount,
      date: entity.date.toIso8601String(),
      note: entity.note,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  Transaction toEntity() {
    return Transaction(
      id: id,
      type: TransactionType.fromJson(type),
      accountId: accountId,
      relatedAccountId: relatedAccountId,
      referenceId: referenceId,
      amount: amount,
      date: DateTime.parse(date),
      note: note,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      type: map['type'] as String,
      accountId: map['account_id'] as String,
      relatedAccountId: map['related_account_id'] as String?,
      referenceId: map['reference_id'] as String?,
      amount: map['amount'] as double,
      date: map['date'] as String,
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'account_id': accountId,
      'related_account_id': relatedAccountId,
      'reference_id': referenceId,
      'amount': amount,
      'date': date,
      'note': note,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}
