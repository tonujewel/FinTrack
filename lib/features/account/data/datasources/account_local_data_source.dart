import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../models/account_model.dart';

/// Account local data source (DAO)
class AccountLocalDataSource {
  final DatabaseHelper _databaseHelper;

  AccountLocalDataSource(this._databaseHelper);

  /// Get all accounts (excluding deleted)
  Future<List<AccountModel>> getAllAccounts() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'accounts',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => AccountModel.fromMap(map)).toList();
  }

  /// Get account by ID
  Future<AccountModel?> getAccountById(String id) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'accounts',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return AccountModel.fromMap(maps.first);
  }

  /// Insert account
  Future<void> insertAccount(AccountModel account) async {
    final db = await _databaseHelper.database;
    await db.insert('accounts', account.toMap());
  }

  /// Update account
  Future<void> updateAccount(AccountModel account) async {
    final db = await _databaseHelper.database;
    await db.update(
      'accounts',
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  /// Soft delete account
  Future<void> deleteAccount(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'accounts',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Restore account
  Future<void> restoreAccount(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'accounts',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get card detail by account ID
  Future<CardDetailModel?> getCardDetailByAccountId(String accountId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'card_details',
      where: 'account_id = ?',
      whereArgs: [accountId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return CardDetailModel.fromMap(maps.first);
  }

  /// Insert card detail
  Future<void> insertCardDetail(CardDetailModel cardDetail) async {
    final db = await _databaseHelper.database;
    await db.insert('card_details', cardDetail.toMap());
  }

  /// Update card detail
  Future<void> updateCardDetail(CardDetailModel cardDetail) async {
    final db = await _databaseHelper.database;
    await db.update(
      'card_details',
      cardDetail.toMap(),
      where: 'id = ?',
      whereArgs: [cardDetail.id],
    );
  }

  /// Calculate account balance (derived from transactions)
  /// Balance = opening_balance + sum(credits) - sum(debits)
  Future<double> calculateBalance(String accountId) async {
    final db = await _databaseHelper.database;

    // Get opening balance
    final accountMaps = await db.query(
      'accounts',
      columns: ['opening_balance'],
      where: 'id = ?',
      whereArgs: [accountId],
      limit: 1,
    );

    if (accountMaps.isEmpty) {
      throw Exception('Account not found');
    }

    final openingBalance = accountMaps.first['opening_balance'] as double;

    // Sum all credits (money in)
    final creditResult = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM transactions
      WHERE to_account_id = ? AND is_deleted = 0
      ''',
      [accountId],
    );
    final credits = creditResult.first['total'] as double;

    // Sum all debits (money out)
    final debitResult = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM transactions
      WHERE from_account_id = ? AND is_deleted = 0
      ''',
      [accountId],
    );
    final debits = debitResult.first['total'] as double;

    return openingBalance + credits - debits;
  }

  /// Execute a transaction (for atomic operations)
  Future<T> executeTransaction<T>(Future<T> Function(Transaction txn) action) async {
    final db = await _databaseHelper.database;
    return await db.transaction(action);
  }
}
