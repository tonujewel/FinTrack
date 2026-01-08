import 'package:equatable/equatable.dart';

/// Client domain entity
class Client extends Equatable {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? note;
  final DateTime createdAt;
  final bool isDeleted;

  const Client({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.note,
    required this.createdAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        email,
        note,
        createdAt,
        isDeleted,
      ];
}
