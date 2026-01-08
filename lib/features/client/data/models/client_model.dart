import '../../domain/entities/client.dart';

class ClientModel {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? note;
  final String createdAt;
  final int isDeleted;

  const ClientModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  factory ClientModel.fromEntity(Client entity) {
    return ClientModel(
      id: entity.id,
      name: entity.name,
      phone: entity.phone,
      email: entity.email,
      note: entity.note,
      createdAt: entity.createdAt.toIso8601String(),
      isDeleted: entity.isDeleted ? 1 : 0,
    );
  }

  Client toEntity() {
    return Client(
      id: id,
      name: name,
      phone: phone,
      email: email,
      note: note,
      createdAt: DateTime.parse(createdAt),
      isDeleted: isDeleted == 1,
    );
  }

  factory ClientModel.fromMap(Map<String, dynamic> map) {
    return ClientModel(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      note: map['note'] as String?,
      createdAt: map['created_at'] as String,
      isDeleted: map['is_deleted'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'note': note,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }
}
