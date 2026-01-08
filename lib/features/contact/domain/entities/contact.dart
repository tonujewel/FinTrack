import 'package:equatable/equatable.dart';
import '../../../../core/constants/constants.dart';

/// Contact domain entity (for loans)
class Contact extends Equatable {
  final String id;
  final String name;
  final ContactType type;
  final String? phone;
  final String? email;
  final String? note;
  final DateTime createdAt;
  final bool isDeleted;

  const Contact({
    required this.id,
    required this.name,
    required this.type,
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
        type,
        phone,
        email,
        note,
        createdAt,
        isDeleted,
      ];
}
