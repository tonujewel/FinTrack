import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_data_source.dart';
import '../models/category_model.dart';

/// Category repository implementation
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDataSource _localDataSource;
  final Uuid _uuid;

  CategoryRepositoryImpl(this._localDataSource, this._uuid);

  @override
  Stream<Either<Failure, List<Category>>> watchCategories() async* {
    try {
      while (true) {
        final models = await _localDataSource.getAllCategories();
        yield Right(models.map((model) => model.toEntity()).toList());
        await Future.delayed(const Duration(seconds: 1));
      }
    } catch (e) {
      yield Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Category>> getCategoryById(String id) async {
    try {
      final model = await _localDataSource.getCategoryById(id);
      if (model == null) {
        return const Left(DatabaseFailure('Category not found'));
      }
      return Right(model.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Category>>> getCategoriesByType(CategoryType type) async {
    try {
      final models = await _localDataSource.getCategoriesByType(type.name);
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Category>>> getRootCategories() async {
    try {
      final models = await _localDataSource.getRootCategories();
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Category>>> getSubcategories(String parentId) async {
    try {
      final models = await _localDataSource.getSubcategories(parentId);
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createCategory({
    required String name,
    required CategoryType type,
    String? parentId,
    String? icon,
    String? color,
  }) async {
    try {
      // Validation
      if (name.trim().isEmpty) {
        return const Left(ValidationFailure('Category name is required'));
      }

      // Validate parent category if provided
      if (parentId != null && parentId.trim().isNotEmpty) {
        final parentModel = await _localDataSource.getCategoryById(parentId);
        if (parentModel == null) {
          return const Left(ValidationFailure('Parent category not found'));
        }

        final parent = parentModel.toEntity();
        // Parent must be same type or 'both'
        if (parent.type != type && parent.type != CategoryType.both) {
          return const Left(ValidationFailure(
            'Parent category type must match or be "both"',
          ));
        }
      }

      final categoryId = _uuid.v4();
      final now = DateTime.now();

      final model = CategoryModel(
        id: categoryId,
        name: name.trim(),
        type: type.name,
        parentId: parentId?.trim(),
        icon: icon?.trim(),
        color: color?.trim(),
        isDeleted: 0,
        createdAt: now.toIso8601String(),
      );

      await _localDataSource.insertCategory(model);
      return Right(categoryId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateCategory(Category category) async {
    try {
      final model = CategoryModel.fromEntity(category);
      await _localDataSource.updateCategory(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(String id) async {
    try {
      // Check if category has subcategories
      final subcategories = await _localDataSource.getSubcategories(id);
      if (subcategories.isNotEmpty) {
        return const Left(BusinessLogicFailure(
          'Cannot delete category with subcategories',
        ));
      }

      await _localDataSource.deleteCategory(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> restoreCategory(String id) async {
    try {
      await _localDataSource.restoreCategory(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
