import 'package:equatable/equatable.dart';
import '../../../../core/constants/constants.dart';

/// Project domain entity
class Project extends Equatable {
  final String id;
  final String? clientId;
  final String name;
  final double totalBudget;
  final String currency;
  final DateTime startDate;
  final DateTime? expectedEndDate;
  final ProjectStatus status;
  final String? note;
  final DateTime createdAt;
  final bool isDeleted;

  const Project({
    required this.id,
    this.clientId,
    required this.name,
    required this.totalBudget,
    required this.currency,
    required this.startDate,
    this.expectedEndDate,
    required this.status,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        clientId,
        name,
        totalBudget,
        currency,
        startDate,
        expectedEndDate,
        status,
        note,
        createdAt,
        isDeleted,
      ];
}

/// Project payment domain entity
class ProjectPayment extends Equatable {
  final String id;
  final String projectId;
  final String accountId;
  final double amount;
  final DateTime receivedDate;
  final String? note;
  final DateTime createdAt;
  final bool isDeleted;

  const ProjectPayment({
    required this.id,
    required this.projectId,
    required this.accountId,
    required this.amount,
    required this.receivedDate,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        projectId,
        accountId,
        amount,
        receivedDate,
        note,
        createdAt,
        isDeleted,
      ];
}

/// Project expense domain entity
class ProjectExpense extends Equatable {
  final String id;
  final String projectId;
  final String categoryId;
  final String accountId;
  final double amount;
  final DateTime date;
  final String? note;
  final DateTime createdAt;
  final bool isDeleted;

  const ProjectExpense({
    required this.id,
    required this.projectId,
    required this.categoryId,
    required this.accountId,
    required this.amount,
    required this.date,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        projectId,
        categoryId,
        accountId,
        amount,
        date,
        note,
        createdAt,
        isDeleted,
      ];
}

/// Project with derived financial data
class ProjectWithFinancials extends Equatable {
  final Project project;
  final double totalPaymentsReceived;
  final double totalExpenses;
  final double remainingAmount;
  final double profit;

  const ProjectWithFinancials({
    required this.project,
    required this.totalPaymentsReceived,
    required this.totalExpenses,
    required this.remainingAmount,
    required this.profit,
  });

  @override
  List<Object?> get props => [
        project,
        totalPaymentsReceived,
        totalExpenses,
        remainingAmount,
        profit,
      ];
}
