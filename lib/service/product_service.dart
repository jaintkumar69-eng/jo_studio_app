import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// `products` — full product data including imageurl (used by shop UI & admin)
  final CollectionReference _products = FirebaseFirestore.instance.collection(
    'products',
  );

  /// `product_details` — product data WITHOUT imageurl (admin/reporting)
  final CollectionReference _details = FirebaseFirestore.instance.collection(
    'product_details',
  );

  // ─── Stream all products ─────────────────────────────────────────────────
  Stream<List<Product>> streamProducts({String? category}) {
    Query query = _products.orderBy('createdAt', descending: true);
    if (category != null && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map(
      (snap) => snap.docs.map(Product.fromFirestore).toList(),
    );
  }

  // ─── Get single product ──────────────────────────────────────────────────
  Future<Product?> getProduct(String id) async {
    final doc = await _products.doc(id).get();
    if (doc.exists) return Product.fromFirestore(doc);
    return null;
  }

  // ─── Add product ─────────────────────────────────────────────────────────
  /// Writes to BOTH collections atomically using a WriteBatch.
  /// Both documents share the same auto-generated ID.
  Future<String> addProduct(Product product) async {
    final batch = _db.batch();

    // Generate a new document ID
    final newDocRef = _products.doc();
    final id = newDocRef.id;

    // 1. Write to `products` (full data, includes imageurl)
    batch.set(newDocRef, product.toFirestore());

    // 2. Write to `product_details` (no imageurl)
    batch.set(_details.doc(id), product.toDetailsFirestore());

    await batch.commit();
    return id;
  }

  // ─── Update product ──────────────────────────────────────────────────────
  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    final batch = _db.batch();

    // Always update `products` with full data (including imageurl if present)
    batch.update(_products.doc(id), data);

    // Update `product_details` with everything EXCEPT imageurl
    final detailData = Map<String, dynamic>.from(data)..remove('imageurl');
    if (detailData.isNotEmpty) {
      batch.update(_details.doc(id), detailData);
    }

    await batch.commit();
  }

  // ─── Delete product ──────────────────────────────────────────────────────
  Future<void> deleteProduct(String id) async {
    final batch = _db.batch();
    batch.delete(_products.doc(id));
    batch.delete(_details.doc(id));
    await batch.commit();
  }

  // ─── Search products ─────────────────────────────────────────────────────
  Future<List<Product>> searchProducts(String query) async {
    final snap = await _products.get();
    final q = query.toLowerCase();
    return snap.docs
        .map(Product.fromFirestore)
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q),
        )
        .toList();
  }

  // ─── Get all categories ───────────────────────────────────────────────────
  Future<List<String>> getCategories() async {
    final snap = await _products.get();
    final cats = snap.docs
        .map((d) => (d.data() as Map)['category'] as String? ?? '')
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    cats.sort();
    return ['All', ...cats];
  }
}
