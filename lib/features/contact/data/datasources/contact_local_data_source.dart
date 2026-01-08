import '../../../../core/database/database_helper.dart';
import '../models/contact_model.dart';

/// Contact local data source (DAO)
class ContactLocalDataSource {
  final DatabaseHelper _databaseHelper;

  ContactLocalDataSource(this._databaseHelper);

  /// Get all contacts (excluding deleted)
  Future<List<ContactModel>> getAllContacts() async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'contacts',
      where: 'is_deleted = ?',
      whereArgs: [0],
      orderBy: 'name ASC',
    );
    return maps.map((map) => ContactModel.fromMap(map)).toList();
  }

  /// Get contact by ID
  Future<ContactModel?> getContactById(String id) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'contacts',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ContactModel.fromMap(maps.first);
  }

  /// Insert contact
  Future<void> insertContact(ContactModel contact) async {
    final db = await _databaseHelper.database;
    await db.insert('contacts', contact.toMap());
  }

  /// Update contact
  Future<void> updateContact(ContactModel contact) async {
    final db = await _databaseHelper.database;
    await db.update(
      'contacts',
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  /// Soft delete contact
  Future<void> deleteContact(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'contacts',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Restore contact
  Future<void> restoreContact(String id) async {
    final db = await _databaseHelper.database;
    await db.update(
      'contacts',
      {'is_deleted': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Search contacts by name
  Future<List<ContactModel>> searchContacts(String query) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'contacts',
      where: 'name LIKE ? AND is_deleted = ?',
      whereArgs: ['%$query%', 0],
      orderBy: 'name ASC',
    );
    return maps.map((map) => ContactModel.fromMap(map)).toList();
  }
}
