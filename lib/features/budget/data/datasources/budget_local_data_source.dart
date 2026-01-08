import '../../../../core/database/database_helper.dart';
import '../models/budget_model.dart';

/// Budget local data source (DAO)
class BudgetLocalDataSource {
  final DatabaseHelper _databaseHelper;

  BudgetLocalDataSource(this._databaseHelper);

  /// Get all budgets (excluding deleted)
  Future<List<BudgetModel>> getAllBudgets() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'budgets',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => BudgetModel.fromMap(map)).toList();
  }

  /// Get budget by ID
  Future<BudgetModel?> getBudgetById(String id) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'budgets',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return BudgetModel.fromMap(maps.first);
  }

  /// Get budget by category
  Future<BudgetModel?> getBudgetByCategory(String categoryId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'budgets',
      where: 'category_id = ? AND is_deleted = ?',
      whereArgs: [categoryId, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return BudgetModel.fromMap(maps.first);
  }

  /// Insert budget
  Future<void> insertBudget(BudgetModel budget) async {
    final db = await _databaseHelper.database;
    await db.insert('budgets', budget.toMap());
  }

  /// Update budget
  Future<void> updateBudget(BudgetModel budget) async {
    final db = await _databaseHelper.database;
    await db.update(
      'budgets',
      budget.toMap(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );
  }

  /// Soft delete budget
  Future<void> deleteBudget(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'budgets',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Restore budget
  Future<void> restoreBudget(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'budgets',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Calculate budget usage (total expenses for category in date range)
  Future<double> calculateBudgetUsage({
    required String categoryId,
    required String startDate,
    required String endDate,
  }) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM expenses
      WHERE category_id = ? AND date >= ? AND date <= ? AND is_deleted = 0
      ''',
      [categoryId, startDate, endDate],
    );
    return result.first['total'] as double;
  }
}
