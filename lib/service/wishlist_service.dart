import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class WishlistService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference _wishlistCol(String userId) =>
      _db.collection('users').doc(userId).collection('wishlist');

  // ─── Stream wishlist ───────────────────────────────────────────────────────
  Stream<List<Product>> streamWishlist(String userId) {
    return _wishlistCol(userId).snapshots().map(
      (snap) => snap.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Product(
          id: doc.id,
          name: data['name'] ?? '',
          category: data['category'] ?? '',
          price: (data['price'] ?? 0).toDouble(),
          oldprice: data['oldprice'] != null
              ? (data['oldprice'] as num).toDouble()
              : null,
          imageurl: data['imageurl'] ?? '',
          description: data['description'] ?? '',
          isFavorite: true,
        );
      }).toList(),
    );
  }

  // ─── Add to wishlist ───────────────────────────────────────────────────────
  Future<void> addToWishlist(String userId, Product product) async {
    await _wishlistCol(userId).doc(product.id).set({
      'name': product.name,
      'category': product.category,
      'price': product.price,
      'oldprice': product.oldprice,
      'imageurl': product.imageurl,
      'description': product.description,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  // ─── Remove from wishlist ──────────────────────────────────────────────────
  Future<void> removeFromWishlist(String userId, String productId) async {
    await _wishlistCol(userId).doc(productId).delete();
  }

  // ─── Check if in wishlist ──────────────────────────────────────────────────
  Future<bool> isInWishlist(String userId, String productId) async {
    final doc = await _wishlistCol(userId).doc(productId).get();
    return doc.exists;
  }

  // ─── Clear all wishlist ───────────────────────────────────────────────────
  Future<void> clearWishlist(String userId) async {
    final snap = await _wishlistCol(userId).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
