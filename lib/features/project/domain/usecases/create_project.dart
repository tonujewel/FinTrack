import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/project_repository.dart';

/// Use case for creating a new project
class CreateProject {
  final ProjectRepository _repository;

  CreateProject(this._repository);

  Future<Either<Failure, String>> call({
    required String name,
    String? clientId,
    required double totalBudget,
    required String currency,
    required DateTime startDate,
    DateTime? expectedEndDate,
    String? note,
  }) async {
    // Business validation
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Project name is required'));
    }

    if (totalBudget <= 0) {
      return const Left(ValidationFailure('Total budget must be greater than zero'));
    }

    if (currency.trim().isEmpty) {
      return const Left(ValidationFailure('Currency is required'));
    }

    if (expectedEndDate != null && expectedEndDate.isBefore(startDate)) {
      return const Left(ValidationFailure('Expected end date cannot be before start date'));
    }

    // Delegate to repository
    return await _repository.createProject(
      name: name,
      clientId: clientId,
      totalBudget: totalBudget,
      currency: currency,
      startDate: startDate,
      expectedEndDate: expectedEndDate,
      note: note,
    );
  }
}
