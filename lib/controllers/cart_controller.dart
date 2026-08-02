import 'package:get/get.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartController extends GetxController {
  final RxList<CartItem> cartItems = <CartItem>[].obs;
  final RxSet<String> _cartProductIds = <String>{}.obs;

  bool isInCart(String productId) => _cartProductIds.contains(productId);

  // ── Add ──────────────────────────────────────────────────────────────────
  void addToCart(Product product, {String size = 'M'}) {
    final existing = cartItems.firstWhereOrNull(
      (item) => item.product.id == product.id && item.selectedSize == size,
    );
    if (existing != null) {
      existing.quantity++;
      // refresh triggers list rebuild for total/subtotal
      cartItems.refresh();
    } else {
      cartItems.add(
        CartItem(product: product, quantity: 1, selectedSize: size),
      );
      _cartProductIds.add(product.id);
    }
    // ✅ No Get.snackbar here at all — snackbar was the GetX error source
  }

  // ── Remove ────────────────────────────────────────────────────────────────
  void removeFromCart(CartItem item) {
    cartItems.remove(item);
    final stillExists = cartItems.any((i) => i.product.id == item.product.id);
    if (!stillExists) _cartProductIds.remove(item.product.id);
  }

  // ── Increase ──────────────────────────────────────────────────────────────
  void increaseQuantity(CartItem item) {
    item.quantity++;
    cartItems.refresh();
  }

  // ── Decrease ──────────────────────────────────────────────────────────────
  void decreaseQuantity(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
      cartItems.refresh();
    } else {
      removeFromCart(item);
    }
  }

  // ── Clear ─────────────────────────────────────────────────────────────────
  void clearCart() {
    cartItems.clear();
    _cartProductIds.clear();
  }

  // ── Totals ────────────────────────────────────────────────────────────────
  double get subtotal =>
      cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get shippingFee => subtotal > 5000 ? 0 : 150;
  double get discount => subtotal * 0.1;
  double get total => subtotal + shippingFee - discount;
  int get itemCount => cartItems.fold(0, (sum, item) => sum + item.quantity);
}
