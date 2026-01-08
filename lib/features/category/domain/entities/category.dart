import 'package:equatable/equatable.dart';
import '../../../../core/constants/constants.dart';

/// Category domain entity
class Category extends Equatable {
  final String id;
  final String name;
  final CategoryType type;
  final String? parentId;
  final String? icon;
  final String? color;
  final bool isDeleted;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.type,
    this.parentId,
    this.icon,
    this.color,
    required this.isDeleted,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        parentId,
        icon,
        color,
        isDeleted,
        createdAt,
      ];
}
