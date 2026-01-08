import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/database/database_helper.dart';
import '../../data/datasources/category_local_data_source.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/usecases/create_category.dart';

// ============================================================================
// Data Layer Providers
// ============================================================================

/// Provider for DatabaseHelper
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper.instance;
});

/// Provider for Category local data source
final categoryLocalDataSourceProvider = Provider<CategoryLocalDataSource>((ref) {
  final databaseHelper = ref.watch(databaseHelperProvider);
  return CategoryLocalDataSource(databaseHelper);
});

// ============================================================================
// Repository Providers
// ============================================================================

/// Provider for UUID generator
final uuidProvider = Provider<Uuid>((ref) => const Uuid());

/// Provider for Category repository
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final localDataSource = ref.watch(categoryLocalDataSourceProvider);
  final uuid = ref.watch(uuidProvider);
  return CategoryRepositoryImpl(localDataSource, uuid);
});

// ============================================================================
// Use Case Providers
// ============================================================================

/// Provider for CreateCategory use case
final createCategoryUseCaseProvider = Provider<CreateCategory>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return CreateCategory(repository);
});

// ============================================================================
// Stream Providers
// ============================================================================

/// Stream provider for all categories
final categoriesStreamProvider = StreamProvider<List<Category>>((ref) async* {
  final repository = ref.watch(categoryRepositoryProvider);
  await for (final result in repository.watchCategories()) {
    yield result.fold(
      (failure) => throw Exception(failure.message),
      (categories) => categories,
    );
  }
});

/// Provider for categories by type
final categoriesByTypeProvider = FutureProvider.family<List<Category>, CategoryType>((ref, type) async {
  final repository = ref.watch(categoryRepositoryProvider);
  final result = await repository.getCategoriesByType(type);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (categories) => categories,
  );
});

/// Provider for root categories
final rootCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(categoryRepositoryProvider);
  final result = await repository.getRootCategories();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (categories) => categories,
  );
});

/// Provider for subcategories
final subcategoriesProvider = FutureProvider.family<List<Category>, String>((ref, parentId) async {
  final repository = ref.watch(categoryRepositoryProvider);
  final result = await repository.getSubcategories(parentId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (categories) => categories,
  );
});

/// Family provider for individual category
final categoryProvider = FutureProvider.family<Category, String>((ref, categoryId) async {
  final repository = ref.watch(categoryRepositoryProvider);
  final result = await repository.getCategoryById(categoryId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (category) => category,
  );
});
