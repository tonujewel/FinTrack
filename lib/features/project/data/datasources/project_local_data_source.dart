import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/constants/constants.dart';
import '../models/project_model.dart';

/// Project local data source (DAO)
/// Handles all database operations for projects
class ProjectLocalDataSource {
  final DatabaseHelper _databaseHelper;

  ProjectLocalDataSource(this._databaseHelper);

  /// Get all projects (non-deleted)
  Future<List<ProjectModel>> getProjects() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableProject,
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => ProjectModel.fromMap(map)).toList();
  }

  /// Get project by ID
  Future<ProjectModel?> getProjectById(String id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableProject,
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return ProjectModel.fromMap(maps.first);
  }

  /// Insert project
  Future<void> insertProject(ProjectModel project) async {
    final db = await _databaseHelper.database;
    await db.insert(
      DatabaseConstants.tableProject,
      project.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update project
  Future<void> updateProject(ProjectModel project) async {
    final db = await _databaseHelper.database;
    await db.update(
      DatabaseConstants.tableProject,
      project.toMap(),
      where: 'id = ?',
      whereArgs: [project.id],
    );
  }

  /// Soft delete project
  Future<void> deleteProject(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      DatabaseConstants.tableProject,
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Restore project
  Future<void> restoreProject(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      DatabaseConstants.tableProject,
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get project payments
  Future<List<ProjectPaymentModel>> getProjectPayments(String projectId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableProjectPayment,
      where: 'project_id = ? AND is_deleted = ?',
      whereArgs: [projectId, 0],
      orderBy: 'received_date DESC',
    );

    return maps.map((map) => ProjectPaymentModel.fromMap(map)).toList();
  }

  /// Insert project payment
  Future<void> insertProjectPayment(ProjectPaymentModel payment) async {
    final db = await _databaseHelper.database;
    await db.insert(
      DatabaseConstants.tableProjectPayment,
      payment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get project expenses
  Future<List<ProjectExpenseModel>> getProjectExpenses(String projectId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableProjectExpense,
      where: 'project_id = ? AND is_deleted = ?',
      whereArgs: [projectId, 0],
      orderBy: 'date DESC',
    );

    return maps.map((map) => ProjectExpenseModel.fromMap(map)).toList();
  }

  /// Insert project expense
  Future<void> insertProjectExpense(ProjectExpenseModel expense) async {
    final db = await _databaseHelper.database;
    await db.insert(
      DatabaseConstants.tableProjectExpense,
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Calculate total payments received for a project (DERIVED)
  Future<double> calculateTotalPayments(String projectId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM ${DatabaseConstants.tableProjectPayment}
      WHERE project_id = ? AND is_deleted = 0
    ''', [projectId]);

    return (result.first['total'] as num).toDouble();
  }

  /// Calculate total expenses for a project (DERIVED)
  Future<double> calculateTotalExpenses(String projectId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM ${DatabaseConstants.tableProjectExpense}
      WHERE project_id = ? AND is_deleted = 0
    ''', [projectId]);

    return (result.first['total'] as num).toDouble();
  }

  /// Execute transaction (for multi-step operations)
  Future<T> executeTransaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await _databaseHelper.database;
    return await db.transaction(action);
  }
}
