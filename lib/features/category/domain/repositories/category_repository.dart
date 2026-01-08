import 'package:dartz/dartz.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/error/failures.dart';
import '../entities/category.dart';

/// Category repository interface
abstract class CategoryRepository {
  /// Watch all categories
  Stream<Either<Failure, List<Category>>> watchCategories();

  /// Get category by ID
  Future<Either<Failure, Category>> getCategoryById(String id);

  /// Get categories by type
  Future<Either<Failure, List<Category>>> getCategoriesByType(CategoryType type);

  /// Get root categories (no parent)
  Future<Either<Failure, List<Category>>> getRootCategories();

  /// Get subcategories of a parent category
  Future<Either<Failure, List<Category>>> getSubcategories(String parentId);

  /// Create category
  Future<Either<Failure, String>> createCategory({
    required String name,
    required CategoryType type,
    String? parentId,
    String? icon,
    String? color,
  });

  /// Update category
  Future<Either<Failure, void>> updateCategory(Category category);

  /// Soft delete category
  Future<Either<Failure, void>> deleteCategory(String id);

  /// Restore category
  Future<Either<Failure, void>> restoreCategory(String id);
}
