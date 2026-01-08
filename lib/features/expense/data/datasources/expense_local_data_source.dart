import '../../../../core/database/database_helper.dart';
import '../models/expense_model.dart';

/// Expense local data source (DAO)
class ExpenseLocalDataSource {
  final DatabaseHelper _databaseHelper;

  ExpenseLocalDataSource(this._databaseHelper);

  /// Get all expenses (excluding deleted)
  Future<List<ExpenseModel>> getAllExpenses() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'expenses',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'date DESC',
    );
    return maps.map((map) => ExpenseModel.fromMap(map)).toList();
  }

  /// Get expense by ID
  Future<ExpenseModel?> getExpenseById(String id) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'expenses',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ExpenseModel.fromMap(maps.first);
  }

  /// Get expenses by category
  Future<List<ExpenseModel>> getExpensesByCategory(String categoryId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'expenses',
      where: 'category_id = ? AND is_deleted = ?',
      whereArgs: [categoryId, 0],
      orderBy: 'date DESC',
    );
    return maps.map((map) => ExpenseModel.fromMap(map)).toList();
  }

  /// Get expenses by account
  Future<List<ExpenseModel>> getExpensesByAccount(String accountId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'expenses',
      where: 'account_id = ? AND is_deleted = ?',
      whereArgs: [accountId, 0],
      orderBy: 'date DESC',
    );
    return maps.map((map) => ExpenseModel.fromMap(map)).toList();
  }

  /// Get expenses by date range
  Future<List<ExpenseModel>> getExpensesByDateRange({
    required String startDate,
    required String endDate,
  }) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'expenses',
      where: 'date >= ? AND date <= ? AND is_deleted = ?',
      whereArgs: [startDate, endDate, 0],
      orderBy: 'date DESC',
    );
    return maps.map((map) => ExpenseModel.fromMap(map)).toList();
  }

  /// Get recurring expenses
  Future<List<ExpenseModel>> getRecurringExpenses() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'expenses',
      where: 'is_recurring = ? AND is_deleted = ?',
      whereArgs: [1, 0],
      orderBy: 'date DESC',
    );
    return maps.map((map) => ExpenseModel.fromMap(map)).toList();
  }

  /// Insert expense
  Future<void> insertExpense(ExpenseModel expense) async {
    final db = await _databaseHelper.database;
    await db.insert('expenses', expense.toMap());
  }

  /// Update expense
  Future<void> updateExpense(ExpenseModel expense) async {
    final db = await _databaseHelper.database;
    await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  /// Soft delete expense
  Future<void> deleteExpense(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'expenses',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Restore expense
  Future<void> restoreExpense(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'expenses',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get total expenses by category in date range
  Future<double> getTotalExpensesByCategory({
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

  /// Get total expenses by account in date range
  Future<double> getTotalExpensesByAccount({
    required String accountId,
    required String startDate,
    required String endDate,
  }) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM expenses
      WHERE account_id = ? AND date >= ? AND date <= ? AND is_deleted = 0
      ''',
      [accountId, startDate, endDate],
    );
    return result.first['total'] as double;
  }
}
