import '../../domain/entities/contact.dart';
import '../../../../core/constants/constants.dart';

/// Contact data model (maps to database table)
class ContactModel {
  final String id;
  final String name;
  final String type; // Stored as string in DB
  final String? phone;
  final String? email;
  final String? note;
  final String createdAt; // ISO 8601 string
  final int isDeleted; // SQLite boolean (0 or 1)

  const ContactModel({
    required this.id,
    required this.name,
    required this.type,
    this.phone,
    this.email,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  /// Convert from domain entity
  factory ContactModel.fromEntity(Contact entity) {
    return ContactModel(
      id: entity.id,
      name: entity.name,
      type: entity.type.name,
      phone: entity.phone,
      email: entity.email,
      note: entity.note,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  /// Convert to domain entity
  Contact toEntity() {
    return Contact(
      id: id,
      name: name,
      type: ContactType.values.firstWhere(
        (e) => e.name == type,
        orElse: () => ContactType.person,
      ),
      phone: phone,
      email: email,
      note: note,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  /// Convert from database map
  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'phone': phone,
      'email': email,
      'note': note,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}
