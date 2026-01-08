import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/project.dart';

/// Project repository interface (domain layer)
abstract class ProjectRepository {
  /// Get all projects (non-deleted)
  Stream<Either<Failure, List<Project>>> watchProjects();

  /// Get project by ID
  Future<Either<Failure, Project>> getProjectById(String id);

  /// Get project with financials (derived data)
  Future<Either<Failure, ProjectWithFinancials>> getProjectWithFinancials(String projectId);

  /// Get all projects with financials
  Stream<Either<Failure, List<ProjectWithFinancials>>> watchProjectsWithFinancials();

  /// Create new project
  Future<Either<Failure, String>> createProject({
    required String name,
    String? clientId,
    required double totalBudget,
    required String currency,
    required DateTime startDate,
    DateTime? expectedEndDate,
    String? note,
  });

  /// Update project
  Future<Either<Failure, void>> updateProject(Project project);

  /// Soft delete project
  Future<Either<Failure, void>> deleteProject(String id);

  /// Restore deleted project
  Future<Either<Failure, void>> restoreProject(String id);

  /// Add project payment (transactional)
  /// This will:
  /// 1. Validate payment doesn't exceed budget
  /// 2. Create project payment record
  /// 3. Create transaction ledger entry
  /// 4. Update account balance (derived)
  Future<Either<Failure, String>> addProjectPayment({
    required String projectId,
    required String accountId,
    required double amount,
    required DateTime receivedDate,
    String? note,
  });

  /// Add project expense (transactional)
  /// This will:
  /// 1. Create project expense record
  /// 2. Create transaction ledger entry
  /// 3. Update account balance (derived)
  Future<Either<Failure, String>> addProjectExpense({
    required String projectId,
    required String categoryId,
    required String accountId,
    required double amount,
    required DateTime date,
    String? note,
  });

  /// Get project payments
  Future<Either<Failure, List<ProjectPayment>>> getProjectPayments(String projectId);

  /// Get project expenses
  Future<Either<Failure, List<ProjectExpense>>> getProjectExpenses(String projectId);

  /// Calculate project remaining amount (derived)
  Future<Either<Failure, double>> calculateRemainingAmount(String projectId);

  /// Calculate project profit (derived)
  Future<Either<Failure, double>> calculateProfit(String projectId);
}
