import '../../../../core/database/database_helper.dart';
import '../models/client_model.dart';

class ClientLocalDataSource {
  final DatabaseHelper _databaseHelper;

  ClientLocalDataSource(this._databaseHelper);

  Future<List<ClientModel>> getAllClients() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'clients',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'name ASC',
    );
    return maps.map((map) => ClientModel.fromMap(map)).toList();
  }

  Future<ClientModel?> getClientById(String id) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'clients',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ClientModel.fromMap(maps.first);
  }

  Future<void> insertClient(ClientModel client) async {
    final db = await _databaseHelper.database;
    await db.insert('clients', client.toMap());
  }

  Future<void> updateClient(ClientModel client) async {
    final db = await _databaseHelper.database;
    await db.update(
      'clients',
      client.toMap(),
      where: 'id = ?',
      whereArgs: [client.id],
    );
  }

  Future<void> deleteClient(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'clients',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> restoreClient(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'clients',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<ClientModel>> searchClients(String query) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'clients',
      where: 'name LIKE ? AND is_deleted = ?',
      whereArgs: ['%$query%', 0],
      orderBy: 'name ASC',
    );
    return maps.map((map) => ClientModel.fromMap(map)).toList();
  }
}
