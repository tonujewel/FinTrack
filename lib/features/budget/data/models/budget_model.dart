import '../../domain/entities/budget.dart';
import '../../../../core/constants/constants.dart';

/// Budget data model (maps to database table)
class BudgetModel {
  final String id;
  final String categoryId;
  final double limitAmount;
  final String period; // Stored as string in DB
  final int rolloverEnabled; // SQLite boolean (0 or 1)
  final String createdAt; // ISO 8601 string
  final int isDeleted; // SQLite boolean (0 or 1)

  const BudgetModel({
    required this.id,
    required this.categoryId,
    required this.limitAmount,
    required this.period,
    required this.rolloverEnabled,
    required this.createdAt,
    required this.isDeleted,
  });

  /// Convert from domain entity
  factory BudgetModel.fromEntity(Budget entity) {
    return BudgetModel(
      id: entity.id,
      categoryId: entity.categoryId,
      limitAmount: entity.limitAmount,
      period: entity.period.name,
      rolloverEnabled: entity.rolloverEnabled ? 1 : 0,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  /// Convert to domain entity
  Budget toEntity() {
    return Budget(
      id: id,
      categoryId: categoryId,
      limitAmount: limitAmount,
      period: BudgetPeriod.values.firstWhere(
        (e) => e.name == period,
        orElse: () => BudgetPeriod.monthly,
      ),
      rolloverEnabled: rolloverEnabled == 1,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  /// Convert from database map
  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as String,
      categoryId: map['category_id'] as String,
      limitAmount: map['limit_amount'] as double,
      period: map['period'] as String,
      rolloverEnabled: map['rollover_enabled'] as int,
      createdAt: map['created_at'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'limit_amount': limitAmount,
      'period': period,
      'rollover_enabled': rolloverEnabled,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}
