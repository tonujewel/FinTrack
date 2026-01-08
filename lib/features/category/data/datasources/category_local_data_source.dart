import '../../../../core/database/database_helper.dart';
import '../models/category_model.dart';

/// Category local data source (DAO)
class CategoryLocalDataSource {
  final DatabaseHelper _databaseHelper;

  CategoryLocalDataSource(this._databaseHelper);

  /// Get all categories (excluding deleted)
  Future<List<CategoryModel>> getAllCategories() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'categories',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'name ASC',
    );
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  /// Get category by ID
  Future<CategoryModel?> getCategoryById(String id) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'categories',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return CategoryModel.fromMap(maps.first);
  }

  /// Get categories by type
  Future<List<CategoryModel>> getCategoriesByType(String type) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'categories',
      where: '(type = ? OR type = ?) AND is_deleted = ?',
      whereArgs: [type, 'both', 0],
      orderBy: 'name ASC',
    );
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  /// Get root categories (no parent)
  Future<List<CategoryModel>> getRootCategories() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'categories',
      where: 'parent_id IS NULL AND is_deleted = ?',
      whereArgs: [0],
      orderBy: 'name ASC',
    );
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  /// Get subcategories of a parent
  Future<List<CategoryModel>> getSubcategories(String parentId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'categories',
      where: 'parent_id = ? AND is_deleted = ?',
      whereArgs: [parentId, 0],
      orderBy: 'name ASC',
    );
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  /// Insert category
  Future<void> insertCategory(CategoryModel category) async {
    final db = await _databaseHelper.database;
    await db.insert('categories', category.toMap());
  }

  /// Update category
  Future<void> updateCategory(CategoryModel category) async {
    final db = await _databaseHelper.database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  /// Soft delete category
  Future<void> deleteCategory(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'categories',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Restore category
  Future<void> restoreCategory(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'categories',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
