import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../../transaction/data/datasources/transaction_local_data_source.dart';
import '../../data/datasources/project_local_data_source.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../domain/repositories/project_repository.dart';
import '../../domain/usecases/create_project.dart';
import '../../domain/usecases/add_project_payment.dart';
import '../../domain/usecases/add_project_expense.dart';
import '../../domain/entities/project.dart';

// Core providers
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

final uuidProvider = Provider<Uuid>((ref) {
  return const Uuid();
});

// Data source providers
final projectLocalDataSourceProvider = Provider<ProjectLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return ProjectLocalDataSource(databaseHelper);
});

final transactionLocalDataSourceProvider = Provider<TransactionLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return TransactionLocalDataSource(databaseHelper);
});

// Repository provider
final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final localDataSource = ref.watch(projectLocalDataSourceProvider);
  final transactionDataSource = ref.watch(transactionLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return ProjectRepositoryImpl(localDataSource, transactionDataSource, uuid);
});

// Use case providers
final createProjectUseCaseProvider = Provider<CreateProject>((ref) {
  final repository = ref.watch(projectRepositoryProvider);
  return CreateProject(repository);
});

final addProjectPaymentUseCaseProvider = Provider<AddProjectPayment>((ref) {
  final repository = ref.watch(projectRepositoryProvider);
  return AddProjectPayment(repository);
});

final addProjectExpenseUseCaseProvider = Provider<AddProjectExpense>((ref) {
  final repository = ref.watch(projectRepositoryProvider);
  return AddProjectExpense(repository);
});

// Stream providers for UI
final projectsStreamProvider = StreamProvider<List<Project>>((ref) async* {
  final repository = ref.watch(projectRepositoryProvider);
  await for (final result in repository.watchProjects()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (projects) => projects,
    );
  }
});

final projectsWithFinancialsStreamProvider = StreamProvider<List<ProjectWithFinancials>>((ref) async* {
  final repository = ref.watch(projectRepositoryProvider);
  await for (final result in repository.watchProjectsWithFinancials()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (projects) => projects,
    );
  }
});

// Individual project provider
final projectProvider = FutureProvider.family<Project, String>((ref, projectId) async {
  final repository = ref.watch(projectRepositoryProvider);
  final result = await repository.getProjectById(projectId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (project) => project,
  );
});

// Project with financials provider
final projectWithFinancialsProvider = FutureProvider.family<ProjectWithFinancials, String>((ref, projectId) async {
  final repository = ref.watch(projectRepositoryProvider);
  final result = await repository.getProjectWithFinancials(projectId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (project) => project,
  );
});
