import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/project_repository.dart';

/// Use case for adding a project payment
/// Demonstrates business logic layer with validation
class AddProjectPayment {
  final ProjectRepository _repository;

  AddProjectPayment(this._repository);

  Future<Either<Failure, String>> call({
    required String projectId,
    required String accountId,
    required double amount,
    required DateTime receivedDate,
    String? note,
  }) async {
    // Business validation
    if (projectId.trim().isEmpty) {
      return const Left(ValidationFailure('Project ID is required'));
    }

    if (accountId.trim().isEmpty) {
      return const Left(ValidationFailure('Account ID is required'));
    }

    if (amount <= 0) {
      return const Left(ValidationFailure('Payment amount must be greater than zero'));
    }

    if (receivedDate.isAfter(DateTime.now())) {
      return const Left(ValidationFailure('Received date cannot be in the future'));
    }

    // Delegate to repository
    return await _repository.addProjectPayment(
      projectId: projectId,
      accountId: accountId,
      amount: amount,
      receivedDate: receivedDate,
      note: note,
    );
  }
}
