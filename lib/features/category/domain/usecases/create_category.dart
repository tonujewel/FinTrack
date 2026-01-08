import 'package:dartz/dartz.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../repositories/category_repository.dart';

/// Use case for creating a new category
class CreateCategory {
  final CategoryRepository _repository;

  CreateCategory(this._repository);

  Future<Either<Failure, String>> call({
    required String name,
    required CategoryType type,
    String? parentId,
    String? icon,
    String? color,
  }) async {
    // Validation
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Category name is required'));
    }

    // Validate parent category if provided
    if (parentId != null && parentId.trim().isNotEmpty) {
      final parentResult = await _repository.getCategoryById(parentId);
      final isValid = parentResult.fold(
        (failure) => false,
        (parent) {
          // Parent must be same type or 'both'
          if (parent.type != type && parent.type != CategoryType.both) {
            return false;
          }
          return true;
        },
      );

      if (!isValid) {
        return const Left(ValidationFailure('Invalid parent category'));
      }
    }

    // Delegate to repository
    return await _repository.createCategory(
      name: name,
      type: type,
      parentId: parentId,
      icon: icon,
      color: color,
    );
  }
}
