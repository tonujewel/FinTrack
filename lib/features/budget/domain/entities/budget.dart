import 'package:equatable/equatable.dart';
import 'package:fin_track/core/constants/constants.dart';

/// Budget domain entity
class Budget extends Equatable {
  final String id;
  final String categoryId;
  final double limitAmount;
  final BudgetPeriod period;
  final bool rolloverEnabled;
  final DateTime createdAt;
  final bool isDeleted;

  const Budget({
    required this.id,
    required this.categoryId,
    required this.limitAmount,
    required this.period,
    required this.rolloverEnabled,
    required this.createdAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        categoryId,
        limitAmount,
        period,
        rolloverEnabled,
        createdAt,
        isDeleted,
      ];
}

/// Budget with usage (derived data)
class BudgetWithUsage extends Equatable {
  final Budget budget;
  final double spent;
  final double remaining;
  final double percentageUsed;

  const BudgetWithUsage({
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.percentageUsed,
  });

  bool get isExceeded => spent > budget.limitAmount;

  @override
  List<Object?> get props => [
        budget,
        spent,
        remaining,
        percentageUsed,
      ];
}
