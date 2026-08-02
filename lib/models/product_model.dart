import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String category; // main category name e.g. "Men"
  final String subCategory; // subcategory name e.g. "Shoes"
  final String type; // type name e.g. "Nike", "Shalwar Kameez"
  final String categoryId; // Firestore category doc id
  final String subCategoryId; // Firestore subcategory doc id
  final String typeId; // Firestore type doc id
  final double price;
  final double? oldprice;
  final String imageurl;
  final String description;
  final int stock;
  final List<String> sizes;
  final bool isFavorite;
  final DateTime? createdAt;

  Product({
    this.id = '',
    required this.name,
    required this.category,
    this.subCategory = '',
    this.type = '',
    this.categoryId = '',
    this.subCategoryId = '',
    this.typeId = '',
    required this.price,
    this.oldprice,
    this.imageurl = '',
    required this.description,
    this.stock = 0,
    this.sizes = const ['S', 'M', 'L', 'XL'],
    this.isFavorite = false,
    this.createdAt,
  });

  int get discountPercent {
    if (oldprice == null || oldprice == 0) return 0;
    return (((oldprice! - price) / oldprice!) * 100).round();
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'category': category,
    'subCategory': subCategory,
    'type': type,
    'categoryId': categoryId,
    'subCategoryId': subCategoryId,
    'typeId': typeId,
    'price': price,
    'oldprice': oldprice,
    'imageurl': imageurl,
    'description': description,
    'stock': stock,
    'sizes': sizes,
    'isFavorite': isFavorite,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  Map<String, dynamic> toDetailsFirestore() => {
    'name': name,
    'category': category,
    'subCategory': subCategory,
    'type': type,
    'categoryId': categoryId,
    'subCategoryId': subCategoryId,
    'typeId': typeId,
    'price': price,
    'oldprice': oldprice,
    'description': description,
    'stock': stock,
    'sizes': sizes,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: d['name'] ?? '',
      category: d['category'] ?? '',
      subCategory: d['subCategory'] ?? '',
      type: d['type'] ?? '',
      categoryId: d['categoryId'] ?? '',
      subCategoryId: d['subCategoryId'] ?? '',
      typeId: d['typeId'] ?? '',
      price: (d['price'] ?? 0).toDouble(),
      oldprice: d['oldprice'] != null
          ? (d['oldprice'] as num).toDouble()
          : null,
      imageurl: d['imageurl'] ?? '',
      description: d['description'] ?? '',
      stock: (d['stock'] ?? 0).toInt(),
      sizes: d['sizes'] != null
          ? List<String>.from(d['sizes'])
          : ['S', 'M', 'L', 'XL'],
      isFavorite: d['isFavorite'] ?? false,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? subCategory,
    String? type,
    String? categoryId,
    String? subCategoryId,
    String? typeId,
    double? price,
    double? oldprice,
    String? imageurl,
    String? description,
    int? stock,
    List<String>? sizes,
    bool? isFavorite,
    DateTime? createdAt,
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    subCategory: subCategory ?? this.subCategory,
    type: type ?? this.type,
    categoryId: categoryId ?? this.categoryId,
    subCategoryId: subCategoryId ?? this.subCategoryId,
    typeId: typeId ?? this.typeId,
    price: price ?? this.price,
    oldprice: oldprice ?? this.oldprice,
    imageurl: imageurl ?? this.imageurl,
    description: description ?? this.description,
    stock: stock ?? this.stock,
    sizes: sizes ?? this.sizes,
    isFavorite: isFavorite ?? this.isFavorite,
    createdAt: createdAt ?? this.createdAt,
  );
}
