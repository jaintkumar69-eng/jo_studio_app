import 'package:ecommerce_app/service/order_service.dart';
import 'package:get/get.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import 'auth_controller.dart';
import 'cart_controller.dart';

class OrderController extends GetxController {
  final OrderService _service = OrderService();
  final AuthController _authController = Get.find<AuthController>();
  final CartController _cartController = Get.find<CartController>();

  final RxList<OrderModel> myOrders = <OrderModel>[].obs;
  final RxList<OrderModel> allOrders = <OrderModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(_authController.userModel, (_) {
      if (_authController.isLoggedIn) {
        _listenMyOrders();
        if (_authController.isAdmin) _listenAllOrders();
      } else {
        myOrders.clear();
        allOrders.clear();
      }
    });
    if (_authController.isLoggedIn) {
      _listenMyOrders();
      if (_authController.isAdmin) _listenAllOrders();
    }
  }

  void _listenMyOrders() {
    _service
        .streamUserOrders(_authController.user!.uid)
        .listen((orders) => myOrders.value = orders);
  }

  void _listenAllOrders() {
    _service.streamAllOrders().listen((orders) => allOrders.value = orders);
  }

  // ─── Place order ──────────────────────────────────────────────────────────
  Future<String?> placeOrder({
    required BillingInfo billingInfo,
    required String paymentMethod,
  }) async {
    if (!_authController.isLoggedIn) return null;
    isLoading.value = true;
    try {
      final user = _authController.user!;
      final items = List<CartItem>.from(_cartController.cartItems);

      final order = OrderModel(
        userId: user.uid,
        userName: user.name,
        userEmail: user.email,
        items: items,
        subtotal: _cartController.subtotal,
        shippingFee: _cartController.shippingFee,
        discount: _cartController.discount,
        total: _cartController.total,
        billingInfo: billingInfo,
        paymentMethod: paymentMethod,
        createdAt: DateTime.now(),
      );

      final orderId = await _service.placeOrder(order);
      _cartController.clearCart();
      return orderId;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to place order: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Admin: Update status ─────────────────────────────────────────────────
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _service.updateOrderStatus(orderId, status);
    Get.snackbar(
      'Updated',
      'Order status changed to ${status.name}',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // ─── Admin: Update tracking ───────────────────────────────────────────────
  Future<void> updateTracking(String orderId, String tracking) async {
    await _service.updateTracking(orderId, tracking);
  }

  // ─── Stats for admin dashboard ────────────────────────────────────────────
  int get pendingCount =>
      allOrders.where((o) => o.status == OrderStatus.pending).length;
  double get totalRevenue => allOrders.fold(0.0, (sum, o) => sum + o.total);
}
