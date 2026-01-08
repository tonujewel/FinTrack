import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/constants/constants.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/project_local_data_source.dart';
import '../models/project_model.dart';
import '../../../transaction/data/datasources/transaction_local_data_source.dart';
import '../../../transaction/data/models/transaction_model.dart';

/// Project repository implementation
class ProjectRepositoryImpl implements ProjectRepository {
  final ProjectLocalDataSource _localDataSource;
  final TransactionLocalDataSource _transactionDataSource;
  final Uuid _uuid;

  ProjectRepositoryImpl(
    this._localDataSource,
    this._transactionDataSource,
    this._uuid,
  );

  @override
  Stream<Either<Failure, List<Project>>> watchProjects() async* {
    try {
      // For simplicity, we'll poll the database
      // In production, consider using sqflite's triggers or a stream controller
      while (true) {
        final projects = await _localDataSource.getProjects();
        yield Right(projects.map((model) => model.toEntity()).toList());
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Project>> getProjectById(String id) async {
    try {
      final project = await _localDataSource.getProjectById(id);
      if (project == null) {
        return const Left(NotFoundFailure('Project not found'));
      }
      return Right(project.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProjectWithFinancials>> getProjectWithFinancials(String projectId) async {
    try {
      final project = await _localDataSource.getProjectById(projectId);
      if (project == null) {
        return const Left(NotFoundFailure('Project not found'));
      }

      final totalPayments = await _localDataSource.calculateTotalPayments(projectId);
      final totalExpenses = await _localDataSource.calculateTotalExpenses(projectId);

      final projectEntity = project.toEntity();
      final remainingAmount = projectEntity.totalBudget - totalPayments;
      final profit = totalPayments - totalExpenses;

      return Right(ProjectWithFinancials(
        project: projectEntity,
        totalPaymentsReceived: totalPayments,
        totalExpenses: totalExpenses,
        remainingAmount: remainingAmount,
        profit: profit,
      ));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<ProjectWithFinancials>>> watchProjectsWithFinancials() async* {
    try {
      while (true) {
        final projects = await _localDataSource.getProjects();
        final List<ProjectWithFinancials> projectsWithFinancials = [];

        for (final project in projects) {
          final totalPayments = await _localDataSource.calculateTotalPayments(project.id);
          final totalExpenses = await _localDataSource.calculateTotalExpenses(project.id);

          final projectEntity = project.toEntity();
          final remainingAmount = projectEntity.totalBudget - totalPayments;
          final profit = totalPayments - totalExpenses;

          projectsWithFinancials.add(ProjectWithFinancials(
            project: projectEntity,
            totalPaymentsReceived: totalPayments,
            totalExpenses: totalExpenses,
            remainingAmount: remainingAmount,
            profit: profit,
          ));
        }

        yield Right(projectsWithFinancials);
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createProject({
    required String name,
    String? clientId,
    required double totalBudget,
    required String currency,
    required DateTime startDate,
    DateTime? expectedEndDate,
    String? note,
  }) async {
    try {
      // Validation
      if (name.trim().isEmpty) {
        return const Left(ValidationFailure('Project name cannot be empty'));
      }
      if (totalBudget <= 0) {
        return const Left(ValidationFailure('Total budget must be greater than zero'));
      }

      final id = _uuid.v4();
      final now = DateTime.now();

      final project = ProjectModel(
        id: id,
        clientId: clientId,
        name: name,
        totalBudget: totalBudget,
        currency: currency,
        startDate: startDate.toIso8601String(),
        expectedEndDate: expectedEndDate?.toIso8601String(),
        status: ProjectStatus.active.toJson(),
        note: note,
        createdAt: now.toIso8601String(),
        isDeleted: 0,
      );

      await _localDataSource.insertProject(project);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateProject(Project project) async {
    try {
      final model = ProjectModel.fromEntity(project);
      await _localDataSource.updateProject(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProject(String id) async {
    try {
      await _localDataSource.deleteProject(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> restoreProject(String id) async {
    try {
      await _localDataSource.restoreProject(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> addProjectPayment({
    required String projectId,
    required String accountId,
    required double amount,
    required DateTime receivedDate,
    String? note,
  }) async {
    try {
      // Validation
      if (amount <= 0) {
        return const Left(ValidationFailure('Payment amount must be greater than zero'));
      }

      // Check if payment exceeds budget
      final projectResult = await getProjectWithFinancials(projectId);
      return projectResult.fold(
        (failure) => Left(failure),
        (projectWithFinancials) async {
          final newTotalPayments = projectWithFinancials.totalPaymentsReceived + amount;
          if (newTotalPayments > projectWithFinancials.project.totalBudget) {
            return const Left(BusinessLogicFailure('Payment would exceed project budget'));
          }

          // Execute as transaction
          final paymentId = _uuid.v4();
          final transactionId = _uuid.v4();
          final now = DateTime.now();

          await _localDataSource.executeTransaction((txn) async {
            // 1. Insert project payment
            final payment = ProjectPaymentModel(
              id: paymentId,
              projectId: projectId,
              accountId: accountId,
              amount: amount,
              receivedDate: receivedDate.toIso8601String(),
              note: note,
              createdAt: now.toIso8601String(),
              isDeleted: 0,
            );
            await txn.insert(
              DatabaseConstants.tableProjectPayment,
              payment.toMap(),
            );

            // 2. Create ledger entry
            final transaction = TransactionModel(
              id: transactionId,
              type: TransactionType.income.toJson(),
              accountId: accountId,
              relatedAccountId: null,
              referenceId: paymentId,
              amount: amount,
              date: receivedDate.toIso8601String(),
              note: note ?? 'Project payment for ${projectWithFinancials.project.name}',
              createdAt: now.toIso8601String(),
              isDeleted: 0,
            );
            await txn.insert(
              DatabaseConstants.tableTransaction,
              transaction.toMap(),
            );
          });

          return Right(paymentId);
        },
      );
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> addProjectExpense({
    required String projectId,
    required String categoryId,
    required String accountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      // Validation
      if (amount <= 0) {
        return const Left(ValidationFailure('Expense amount must be greater than zero'));
      }

      // Execute as transaction
      final expenseId = _uuid.v4();
      final transactionId = _uuid.v4();
      final now = DateTime.now();

      await _localDataSource.executeTransaction((txn) async {
        // 1. Insert project expense
        final expense = ProjectExpenseModel(
          id: expenseId,
          projectId: projectId,
          categoryId: categoryId,
          accountId: accountId,
          amount: amount,
          date: date.toIso8601String(),
          note: note,
          createdAt: now.toIso8601String(),
          isDeleted: 0,
        );
        await txn.insert(
          DatabaseConstants.tableProjectExpense,
          expense.toMap(),
        );

        // 2. Create ledger entry
        final transaction = TransactionModel(
          id: transactionId,
          type: TransactionType.expense.toJson(),
          accountId: accountId,
          relatedAccountId: null,
          referenceId: expenseId,
          amount: amount,
          date: date.toIso8601String(),
          note: note ?? 'Project expense',
          createdAt: now.toIso8601String(),
          isDeleted: 0,
        );
        await txn.insert(
          DatabaseConstants.tableTransaction,
          transaction.toMap(),
        );
      });

      return Right(expenseId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ProjectPayment>>> getProjectPayments(String projectId) async {
    try {
      final payments = await _localDataSource.getProjectPayments(projectId);
      return Right(payments.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ProjectExpense>>> getProjectExpenses(String projectId) async {
    try {
      final expenses = await _localDataSource.getProjectExpenses(projectId);
      return Right(expenses.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> calculateRemainingAmount(String projectId) async {
    try {
      final projectResult = await getProjectWithFinancials(projectId);
      return projectResult.fold(
        (failure) => Left(failure),
        (projectWithFinancials) => Right(projectWithFinancials.remainingAmount),
      );
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> calculateProfit(String projectId) async {
    try {
      final projectResult = await getProjectWithFinancials(projectId);
      return projectResult.fold(
        (failure) => Left(failure),
        (projectWithFinancials) => Right(projectWithFinancials.profit),
      );
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
