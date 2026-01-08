import '../../domain/entities/category.dart';
import '../../../../core/constants/constants.dart';

/// Category data model (maps to database table)
class CategoryModel {
  final String id;
  final String name;
  final String type; // Stored as string in DB
  final String? parentId;
  final String? icon;
  final String? color;
  final int isDeleted; // SQLite boolean (0 or 1)
  final String createdAt; // ISO 8601 string

  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    this.parentId,
    this.icon,
    this.color,
    required this.isDeleted,
    required this.createdAt,
  });

  /// Convert from domain entity
  factory CategoryModel.fromEntity(Category entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      type: entity.type.name,
      parentId: entity.parentId,
      icon: entity.icon,
      color: entity.color,
      isDeleted: entity.isDeleted ? 1 : 0,
      createdAt: entity.createdAt.toIso8601String(),
    );
  }

  /// Convert to domain entity
  Category toEntity() {
    return Category(
      id: id,
      name: name,
      type: CategoryType.values.firstWhere(
        (e) => e.name == type,
        orElse: () => CategoryType.expense,
      ),
      parentId: parentId,
      icon: icon,
      color: color,
      isDeleted: isDeleted == 1,
      createdAt: DateTime.parse(createdAt),
    );
  }

  /// Convert from database map
  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] as String,
      parentId: map['parent_id'] as String?,
      icon: map['icon'] as String?,
      color: map['color'] as String?,
      isDeleted: map['is_deleted'] as int,
      createdAt: map['created_at'] as String,
    );
  }

  /// Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'parent_id': parentId,
      'icon': icon,
      'color': color,
      'is_deleted': isDeleted,
      'created_at': createdAt,
    };
  }
}
