import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/constants/constants.dart';
import '../models/transaction_model.dart';

/// Transaction local data source (DAO)
class TransactionLocalDataSource {
  final DatabaseHelper _databaseHelper;

  TransactionLocalDataSource(this._databaseHelper);

  /// Get all transactions
  Future<List<TransactionModel>> getTransactions({
    String? accountId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await _databaseHelper.database;

    String where = 'is_deleted = ?';
    List<dynamic> whereArgs = [0];

    if (accountId != null) {
      where += ' AND account_id = ?';
      whereArgs.add(accountId);
    }

    if (startDate != null) {
      where += ' AND date >= ?';
      whereArgs.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      where += ' AND date <= ?';
      whereArgs.add(endDate.toIso8601String());
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTransaction,
      where: where,
      whereArgs: whereArgs,
      orderBy: 'date DESC, created_at DESC',
    );

    return maps.map((map) => TransactionModel.fromMap(map)).toList();
  }

  /// Get transaction by ID
  Future<TransactionModel?> getTransactionById(String id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTransaction,
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return TransactionModel.fromMap(maps.first);
  }

  /// Insert transaction
  Future<void> insertTransaction(TransactionModel transaction) async {
    final db = await _databaseHelper.database;
    await db.insert(
      DatabaseConstants.tableTransaction,
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Calculate account balance (DERIVED)
  /// Balance = opening_balance + income - expenses
  Future<double> calculateAccountBalance(String accountId) async {
    final db = await _databaseHelper.database;

    // Get opening balance
    final accountResult = await db.query(
      DatabaseConstants.tableAccount,
      columns: ['opening_balance'],
      where: 'id = ?',
      whereArgs: [accountId],
      limit: 1,
    );

    if (accountResult.isEmpty) return 0.0;

    final openingBalance = accountResult.first['opening_balance'] as double;

    // Calculate income (money coming in)
    final incomeResult = await db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM ${DatabaseConstants.tableTransaction}
      WHERE account_id = ? 
        AND type IN ('income', 'loan') 
        AND is_deleted = 0
    ''', [accountId]);

    final income = (incomeResult.first['total'] as num).toDouble();

    // Calculate expenses (money going out)
    final expenseResult = await db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM ${DatabaseConstants.tableTransaction}
      WHERE account_id = ? 
        AND type = 'expense' 
        AND is_deleted = 0
    ''', [accountId]);

    final expenses = (expenseResult.first['total'] as num).toDouble();

    // Calculate transfers out
    final transferOutResult = await db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM ${DatabaseConstants.tableTransaction}
      WHERE account_id = ? 
        AND type = 'transfer' 
        AND is_deleted = 0
    ''', [accountId]);

    final transferOut = (transferOutResult.first['total'] as num).toDouble();

    // Calculate transfers in
    final transferInResult = await db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM ${DatabaseConstants.tableTransaction}
      WHERE related_account_id = ? 
        AND type = 'transfer' 
        AND is_deleted = 0
    ''', [accountId]);

    final transferIn = (transferInResult.first['total'] as num).toDouble();

    return openingBalance + income + transferIn - expenses - transferOut;
  }

  /// Get monthly category totals (DERIVED)
  Future<Map<String, double>> getMonthlyCategoryTotals(
    DateTime month,
  ) async {
    final db = await _databaseHelper.database;

    final startDate = DateTime(month.year, month.month, 1);
    final endDate = DateTime(month.year, month.month + 1, 0);

    final result = await db.rawQuery('''
      SELECT 
        e.category_id,
        SUM(e.amount) as total
      FROM ${DatabaseConstants.tableExpense} e
      WHERE e.date >= ? 
        AND e.date <= ? 
        AND e.is_deleted = 0
      GROUP BY e.category_id
    ''', [
      startDate.toIso8601String(),
      endDate.toIso8601String(),
    ]);

    final Map<String, double> totals = {};
    for (final row in result) {
      totals[row['category_id'] as String] = (row['total'] as num).toDouble();
    }

    return totals;
  }
}
