import 'package:equatable/equatable.dart';

/// Expense domain entity
class Expense extends Equatable {
  final String id;
  final String categoryId;
  final String accountId;
  final double amount;
  final DateTime date;
  final bool isRecurring;
  final String? note;
  final DateTime createdAt;
  final bool isDeleted;

  const Expense({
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

  @override
  List<Object?> get props => [
        id,
        categoryId,
        accountId,
        amount,
        date,
        isRecurring,
        note,
        createdAt,
        isDeleted,
      ];
}
