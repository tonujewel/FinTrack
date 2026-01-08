import '../../domain/entities/account.dart';
import '../../../../core/constants/constants.dart';

/// Account data model (maps to database table)
class AccountModel {
  final String id;
  final String name;
  final String type; // Stored as string in DB
  final String currency;
  final double openingBalance;
  final String? note;
  final int isActive; // SQLite boolean (0 or 1)
  final String createdAt; // ISO 8601 string
  final int isDeleted; // SQLite boolean (0 or 1)

  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.openingBalance,
    this.note,
    required this.isActive,
    required this.createdAt,
    required this.isDeleted,
  });

  /// Convert from domain entity
  factory AccountModel.fromEntity(Account entity) {
    return AccountModel(
      id: entity.id,
      name: entity.name,
      type: entity.type.name,
      currency: entity.currency,
      openingBalance: entity.openingBalance,
      note: entity.note,
      isActive: entity.isActive ? 1 : 0,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  /// Convert to domain entity
  Account toEntity() {
    return Account(
      id: id,
      name: name,
      type: AccountType.values.firstWhere(
        (e) => e.name == type,
        orElse: () => AccountType.cash,
      ),
      currency: currency,
      openingBalance: openingBalance,
      note: note,
      isActive: isActive == 1,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  /// Convert from database map
  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      currency: map['currency'] as String,
      openingBalance: map['opening_balance'] as double,
      note: map['note'] as String?,
      isActive: map['is_active'] as int,
      createdAt: map['created_at'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'currency': currency,
      'opening_balance': openingBalance,
      'note': note,
      'is_active': isActive,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}

/// Card detail data model
class CardDetailModel {
  final String id;
  final String accountId;
  final double creditLimit;
  final int billingCycleDay;
  final int dueDay;
  final double interestRate;
  final String createdAt;

  const CardDetailModel({
    required this.id,
    required this.accountId,
    required this.creditLimit,
    required this.billingCycleDay,
    required this.dueDay,
    required this.interestRate,
    required this.createdAt,
  });

  /// Convert from domain entity
  factory CardDetailModel.fromEntity(CardDetail entity) {
    return CardDetailModel(
      id: entity.id,
      accountId: entity.accountId,
      creditLimit: entity.creditLimit,
      billingCycleDay: entity.billingCycleDay,
      dueDay: entity.dueDay,
      interestRate: entity.interestRate,
      createdAt: entity.createdAt.toIso8601String(),
    );
  }

  /// Convert to domain entity
  CardDetail toEntity() {
    return CardDetail(
      id: id,
      accountId: accountId,
      creditLimit: creditLimit,
      billingCycleDay: billingCycleDay,
      dueDay: dueDay,
      interestRate: interestRate,
      createdAt: DateTime.parse(createdAt),
    );
  }

  /// Convert from database map
  factory CardDetailModel.fromMap(Map<String, dynamic> map) {
    return CardDetailModel(
      id: map['id'] as String,
      accountId: map['account_id'] as String,
      creditLimit: map['credit_limit'] as double,
      billingCycleDay: map['billing_cycle_day'] as int,
      dueDay: map['due_day'] as int,
      interestRate: map['interest_rate'] as double,
      createdAt: map['created_at'] as String,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'account_id': accountId,
      'credit_limit': creditLimit,
      'billing_cycle_day': billingCycleDay,
      'due_day': dueDay,
      'interest_rate': interestRate,
      'created_at': createdAt,
    };
  }
}
