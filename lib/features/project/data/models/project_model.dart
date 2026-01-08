import '../../domain/entities/project.dart';
import '../../../../core/constants/constants.dart';

/// Project data model (for database mapping)
class ProjectModel {
  final String id;
  final String? clientId;
  final String name;
  final double totalBudget;
  final String currency;
  final String startDate;
  final String? expectedEndDate;
  final String status;
  final String? note;
  final String createdAt;
  final int isDeleted;

  ProjectModel({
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

  /// Convert from domain entity to model
  factory ProjectModel.fromEntity(Project entity) {
    return ProjectModel(
      id: entity.id,
      clientId: entity.clientId,
      name: entity.name,
      totalBudget: entity.totalBudget,
      currency: entity.currency,
      startDate: entity.startDate.toIso8601String(),
      expectedEndDate: entity.expectedEndDate?.toIso8601String(),
      status: entity.status.toJson(),
      note: entity.note,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  /// Convert to domain entity
  Project toEntity() {
    return Project(
      id: id,
      clientId: clientId,
      name: name,
      totalBudget: totalBudget,
      currency: currency,
      startDate: DateTime.parse(startDate),
      expectedEndDate: expectedEndDate != null ? DateTime.parse(expectedEndDate!) : null,
      status: ProjectStatus.fromJson(status),
      note: note,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  /// Convert from database map
  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      id: map['id'] as String,
      clientId: map['client_id'] as String?,
      name: map['name'] as String,
      totalBudget: map['total_budget'] as double,
      currency: map['currency'] as String,
      startDate: map['start_date'] as String,
      expectedEndDate: map['expected_end_date'] as String?,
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
      'client_id': clientId,
      'name': name,
      'total_budget': totalBudget,
      'currency': currency,
      'start_date': startDate,
      'expected_end_date': expectedEndDate,
      'status': status,
      'note': note,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}

/// Project payment data model
class ProjectPaymentModel {
  final String id;
  final String projectId;
  final String accountId;
  final double amount;
  final String receivedDate;
  final String? note;
  final String createdAt;
  final int isDeleted;

  ProjectPaymentModel({
    required this.id,
    required this.projectId,
    required this.accountId,
    required this.amount,
    required this.receivedDate,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  factory ProjectPaymentModel.fromEntity(ProjectPayment entity) {
    return ProjectPaymentModel(
      id: entity.id,
      projectId: entity.projectId,
      accountId: entity.accountId,
      amount: entity.amount,
      receivedDate: entity.receivedDate.toIso8601String(),
      note: entity.note,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  ProjectPayment toEntity() {
    return ProjectPayment(
      id: id,
      projectId: projectId,
      accountId: accountId,
      amount: amount,
      receivedDate: DateTime.parse(receivedDate),
      note: note,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  factory ProjectPaymentModel.fromMap(Map<String, dynamic> map) {
    return ProjectPaymentModel(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      accountId: map['account_id'] as String,
      amount: map['amount'] as double,
      receivedDate: map['received_date'] as String,
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'project_id': projectId,
      'account_id': accountId,
      'amount': amount,
      'received_date': receivedDate,
      'note': note,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}

/// Project expense data model
class ProjectExpenseModel {
  final String id;
  final String projectId;
  final String categoryId;
  final String accountId;
  final double amount;
  final String date;
  final String? note;
  final String createdAt;
  final int isDeleted;

  ProjectExpenseModel({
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

  factory ProjectExpenseModel.fromEntity(ProjectExpense entity) {
    return ProjectExpenseModel(
      id: entity.id,
      projectId: entity.projectId,
      categoryId: entity.categoryId,
      accountId: entity.accountId,
      amount: entity.amount,
      date: entity.date.toIso8601String(),
      note: entity.note,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  ProjectExpense toEntity() {
    return ProjectExpense(
      id: id,
      projectId: projectId,
      categoryId: categoryId,
      accountId: accountId,
      amount: amount,
      date: DateTime.parse(date),
      note: note,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  factory ProjectExpenseModel.fromMap(Map<String, dynamic> map) {
    return ProjectExpenseModel(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      categoryId: map['category_id'] as String,
      accountId: map['account_id'] as String,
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
      'project_id': projectId,
      'category_id': categoryId,
      'account_id': accountId,
      'amount': amount,
      'date': date,
      'note': note,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}
