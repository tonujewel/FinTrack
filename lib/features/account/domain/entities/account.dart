import 'package:equatable/equatable.dart';
import 'package:fin_track/core/constants/constants.dart';

/// Account domain entity (unified for all account types)
class Account extends Equatable {
  final String id;
  final String name;
  final AccountType type;
  final String currency;
  final double openingBalance;
  final String? note;
  final bool isActive;
  final DateTime createdAt;
  final bool isDeleted;

  const Account({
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

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        currency,
        openingBalance,
        note,
        isActive,
        createdAt,
        isDeleted,
      ];
}

/// Card detail entity (optional, linked to account)
class CardDetail extends Equatable {
  final String id;
  final String accountId;
  final double creditLimit;
  final int billingCycleDay;
  final int dueDay;
  final double interestRate;
  final DateTime createdAt;

  const CardDetail({
    required this.id,
    required this.accountId,
    required this.creditLimit,
    required this.billingCycleDay,
    required this.dueDay,
    required this.interestRate,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        accountId,
        creditLimit,
        billingCycleDay,
        dueDay,
        interestRate,
        createdAt,
      ];
}

/// Account with balance (derived data)
class AccountWithBalance extends Equatable {
  final Account account;
  final double currentBalance;
  final CardDetail? cardDetail;

  const AccountWithBalance({
    required this.account,
    required this.currentBalance,
    this.cardDetail,
  });

  @override
  List<Object?> get props => [account, currentBalance, cardDetail];
}
