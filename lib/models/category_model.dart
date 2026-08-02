import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String id;
  final String name;
  final String icon; // emoji icon e.g. "👔"
  final int order;
  final DateTime? createdAt;

  CategoryModel({
    this.id = '',
    required this.name,
    required this.icon,
    this.order = 0,
    this.createdAt,
  });

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return CategoryModel(
      id: doc.id,
      name: d['name'] ?? '',
      icon: d['icon'] ?? '🛍️',
      order: (d['order'] ?? 0).toInt(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'icon': icon,
    'order': order,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };
}

class SubCategoryModel {
  final String id;
  final String parentId; // CategoryModel.id
  final String name;
  final String icon;
  final int order;
  final DateTime? createdAt;

  SubCategoryModel({
    this.id = '',
    required this.parentId,
    required this.name,
    required this.icon,
    this.order = 0,
    this.createdAt,
  });

  factory SubCategoryModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return SubCategoryModel(
      id: doc.id,
      parentId: d['parentId'] ?? '',
      name: d['name'] ?? '',
      icon: d['icon'] ?? '🏷️',
      order: (d['order'] ?? 0).toInt(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'parentId': parentId,
    'name': name,
    'icon': icon,
    'order': order,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };
}

/// 3rd level — a "type" under a subcategory.
/// e.g. under "Clothes" → Shirts, Pants, Shalwar Kameez, Shorts
/// e.g. under "Shoes"   → Nike, Jogging Shoes, Formal Shoes
class TypeModel {
  final String id;
  final String parentId; // SubCategoryModel.id
  final String name;
  final String icon;
  final int order;
  final DateTime? createdAt;

  TypeModel({
    this.id = '',
    required this.parentId,
    required this.name,
    required this.icon,
    this.order = 0,
    this.createdAt,
  });

  factory TypeModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return TypeModel(
      id: doc.id,
      parentId: d['parentId'] ?? '',
      name: d['name'] ?? '',
      icon: d['icon'] ?? '🏷️',
      order: (d['order'] ?? 0).toInt(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'parentId': parentId,
    'name': name,
    'icon': icon,
    'order': order,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };
}
