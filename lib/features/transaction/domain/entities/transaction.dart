import 'package:equatable/equatable.dart';
import '../../../../core/constants/constants.dart';

/// Unified transaction (ledger) domain entity
/// This is the single source of truth for all money movements
class Transaction extends Equatable {
  final String id;
  final TransactionType type;
  final String accountId;
  final String? relatedAccountId;
  final String? referenceId; // Links to expense, project payment, loan transaction, etc.
  final double amount;
  final DateTime date;
  final String? note;
  final DateTime createdAt;
  final bool isDeleted;

  const Transaction({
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

  @override
  List<Object?> get props => [
        id,
        type,
        accountId,
        relatedAccountId,
        referenceId,
        amount,
        date,
        note,
        createdAt,
        isDeleted,
      ];
}
