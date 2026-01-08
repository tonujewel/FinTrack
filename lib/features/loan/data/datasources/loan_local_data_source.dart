import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../models/loan_model.dart';

/// Loan local data source (DAO)
class LoanLocalDataSource {
  final DatabaseHelper _databaseHelper;

  LoanLocalDataSource(this._databaseHelper);

  /// Get all loans (excluding deleted)
  Future<List<LoanModel>> getAllLoans() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'loans',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => LoanModel.fromMap(map)).toList();
  }

  /// Get loan by ID
  Future<LoanModel?> getLoanById(String id) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'loans',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return LoanModel.fromMap(maps.first);
  }

  /// Insert loan
  Future<void> insertLoan(LoanModel loan) async {
    final db = await _databaseHelper.database;
    await db.insert('loans', loan.toMap());
  }

  /// Update loan
  Future<void> updateLoan(LoanModel loan) async {
    final db = await _databaseHelper.database;
    await db.update(
      'loans',
      loan.toMap(),
      where: 'id = ?',
      whereArgs: [loan.id],
    );
  }

  /// Soft delete loan
  Future<void> deleteLoan(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'loans',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Restore loan
  Future<void> restoreLoan(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'loans',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get loan transactions by loan ID
  Future<List<LoanTransactionModel>> getLoanTransactions(String loanId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'loan_transactions',
      where: 'loan_id = ? AND is_deleted = ?',
      whereArgs: [loanId, 0],
      orderBy: 'date DESC',
    );
    return maps.map((map) => LoanTransactionModel.fromMap(map)).toList();
  }

  /// Insert loan transaction
  Future<void> insertLoanTransaction(LoanTransactionModel transaction) async {
    final db = await _databaseHelper.database;
    await db.insert('loan_transactions', transaction.toMap());
  }

  /// Calculate total repaid for a loan
  Future<double> calculateTotalRepaid(String loanId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM loan_transactions
      WHERE loan_id = ? AND transaction_type = ? AND is_deleted = 0
      ''',
      [loanId, 'repayment'],
    );
    return result.first['total'] as double;
  }

  /// Calculate total interest paid for a loan
  Future<double> calculateTotalInterestPaid(String loanId) async {
    final db = await _databaseHelper.database;
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM loan_transactions
      WHERE loan_id = ? AND transaction_type = ? AND is_deleted = 0
      ''',
      [loanId, 'interest'],
    );
    return result.first['total'] as double;
  }

  /// Calculate remaining balance for a loan
  /// Balance = principal_amount - total_repaid
  Future<double> calculateRemainingBalance(String loanId) async {
    final db = await _databaseHelper.database;

    // Get principal amount
    final loanMaps = await db.query(
      'loans',
      columns: ['principal_amount'],
      where: 'id = ?',
      whereArgs: [loanId],
      limit: 1,
    );

    if (loanMaps.isEmpty) {
      throw Exception('Loan not found');
    }

    final principalAmount = loanMaps.first['principal_amount'] as double;
    final totalRepaid = await calculateTotalRepaid(loanId);

    return principalAmount - totalRepaid;
  }

  /// Execute a transaction (for atomic operations)
  Future<T> executeTransaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await _databaseHelper.database;
    return await db.transaction(action);
  }
}
