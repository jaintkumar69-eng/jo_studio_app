import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderService {
  final CollectionReference _col = FirebaseFirestore.instance.collection(
    'orders',
  );

  // ─── Place order ──────────────────────────────────────────────────────────
  Future<String> placeOrder(OrderModel order) async {
    final docRef = await _col.add(order.toFirestore());
    return docRef.id;
  }

  // ─── Stream user orders ───────────────────────────────────────────────────
  Stream<List<OrderModel>> streamUserOrders(String userId) {
    return _col
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => OrderModel.fromFirestore(doc)).toList(),
        );
  }

  // ─── Stream ALL orders (admin) ────────────────────────────────────────────
  Stream<List<OrderModel>> streamAllOrders() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => OrderModel.fromFirestore(doc)).toList(),
        );
  }

  // ─── Update order status (admin) ─────────────────────────────────────────
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _col.doc(orderId).update({'status': status.name});
  }

  // ─── Update tracking number (admin) ──────────────────────────────────────
  Future<void> updateTracking(String orderId, String tracking) async {
    await _col.doc(orderId).update({'trackingNumber': tracking});
  }

  // ─── Get total revenue (admin) ────────────────────────────────────────────
  Future<double> getTotalRevenue() async {
    final snap = await _col.where('status', isNotEqualTo: 'cancelled').get();
    return snap.docs.fold<double>(0.0, (sum, doc) {
      final data = doc.data() as Map<String, dynamic>;
      return sum + ((data['total'] ?? 0) as num).toDouble();
    });
  }
}
