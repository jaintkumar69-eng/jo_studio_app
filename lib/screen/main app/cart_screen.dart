import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/screen/check%20out%20flow/checkout_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/cart_controller.dart';
import '../../models/cart_item_model.dart';
import '../../utils/app_textstyle.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CartController cart = Get.find<CartController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        title: Obx(
          () => Text(
            'My Cart (${cart.itemCount})',
            style: AppTextstyle.withColor(
              AppTextstyle.h3,
              isDark ? Colors.white : Colors.black,
            ),
          ),
        ),
        actions: [
          Obx(
            () => cart.cartItems.isNotEmpty
                ? TextButton(
                    onPressed: () => _confirmClear(context, cart),
                    child: Text(
                      'Clear All',
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodymedium,
                        Colors.red.shade400,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Obx(
        () => cart.cartItems.isEmpty
            ? _buildEmptyCart(context, isDark)
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      itemCount: cart.cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cart.cartItems[index];
                        return _CartTile(
                          // unique key prevents Dismissible conflicts
                          key: ValueKey(
                            '${item.product.id}_${item.selectedSize}',
                          ),
                          item: item,
                          cart: cart,
                          isDark: isDark,
                        );
                      },
                    ),
                  ),
                  _buildSummary(context, isDark, cart),
                ],
              ),
      ),
    );
  }

  // ── Summary ───────────────────────────────────────────────────────────────
  Widget _buildSummary(BuildContext context, bool isDark, CartController cart) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ Single isolated Obx just for totals row
          Obx(
            () => Column(
              children: [
                _summaryRow(
                  context,
                  isDark,
                  'Subtotal',
                  'Rs ${cart.subtotal.toStringAsFixed(0)}',
                ),
                _summaryRow(
                  context,
                  isDark,
                  'Shipping',
                  cart.shippingFee == 0
                      ? 'Free'
                      : 'Rs ${cart.shippingFee.toStringAsFixed(0)}',
                  valueColor: cart.shippingFee == 0 ? Colors.green : null,
                ),
                _summaryRow(
                  context,
                  isDark,
                  'Discount (10%)',
                  '- Rs ${cart.discount.toStringAsFixed(0)}',
                  valueColor: Colors.green,
                ),
                Divider(
                  height: 20,
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(
                          AppTextstyle.h3,
                          FontWeight.bold,
                        ),
                        isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    Text(
                      'Rs ${cart.total.toStringAsFixed(0)}',
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(
                          AppTextstyle.h3,
                          FontWeight.bold,
                        ),
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Get.to(() => const CheckoutScreen()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Proceed to Checkout',
                style: AppTextstyle.withColor(
                  AppTextstyle.buttonmedium,
                  Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    BuildContext context,
    bool isDark,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextstyle.withColor(
              AppTextstyle.bodymedium,
              isDark ? Colors.grey[400]! : Colors.grey[600]!,
            ),
          ),
          Text(
            value,
            style: AppTextstyle.withColor(
              AppTextstyle.bodymedium,
              valueColor ?? (isDark ? Colors.white : Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCart(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 68,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Your cart is empty',
            style: AppTextstyle.withColor(
              AppTextstyle.h2,
              isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add items to your cart to get started',
            style: AppTextstyle.withColor(
              AppTextstyle.bodymedium,
              isDark ? Colors.grey[400]! : Colors.grey[600]!,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Start Shopping',
              style: AppTextstyle.withColor(
                AppTextstyle.buttonmedium,
                Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context, CartController cart) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear Cart'),
        content: const Text('Remove all items from your cart?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              cart.clearCart();
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

// ✅ Each cart item is its own StatelessWidget.
// It uses Obx only on the quantity text — isolated reactive scope,
// no interference with the parent ListView's Obx.
class _CartTile extends StatelessWidget {
  final CartItem item;
  final CartController cart;
  final bool isDark;

  const _CartTile({
    super.key,
    required this.item,
    required this.cart,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('d_${item.product.id}_${item.selectedSize}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => cart.removeFromCart(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.10),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ────────────────────────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
              child: SizedBox(
                width: 100,
                height: 110,
                child: _img(item.product.imageurl),
              ),
            ),

            // ── Details ───────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + delete
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.product.name,
                            style: AppTextstyle.withColor(
                              AppTextstyle.withWeight(
                                AppTextstyle.bodymedium,
                                FontWeight.w600,
                              ),
                              isDark ? Colors.white : Colors.black,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => cart.removeFromCart(item),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.delete_outline,
                              color: Colors.red.shade400,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Size badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Size: ${item.selectedSize}',
                        style: AppTextstyle.withColor(
                          AppTextstyle.bodysmall,
                          Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Price + stepper
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Rs ${item.product.price.toStringAsFixed(0)}',
                          style: AppTextstyle.withColor(
                            AppTextstyle.withWeight(
                              AppTextstyle.h3,
                              FontWeight.bold,
                            ),
                            Theme.of(context).primaryColor,
                          ),
                        ),

                        // ✅ Obx ONLY wraps the quantity number text.
                        // Nothing else is reactive here.
                        Row(
                          children: [
                            _btn(
                              context,
                              Icons.remove,
                              () => cart.decreaseQuantity(item),
                            ),
                            SizedBox(
                              width: 32,
                              child: Obx(
                                () => Text(
                                  '${item.rxQuantity.value}',
                                  textAlign: TextAlign.center,
                                  style: AppTextstyle.withColor(
                                    AppTextstyle.withWeight(
                                      AppTextstyle.bodymedium,
                                      FontWeight.bold,
                                    ),
                                    isDark ? Colors.white : Colors.black,
                                  ),
                                ),
                              ),
                            ),
                            _btn(
                              context,
                              Icons.add,
                              () => cart.increaseQuantity(item),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _btn(BuildContext context, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }

  Widget _img(String url) {
    if (url.isEmpty) {
      return Container(
        color: Colors.grey.shade200,
        child: const Icon(Icons.image_not_supported, color: Colors.grey),
      );
    }
    if (url.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          color: Colors.grey.shade200,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        errorWidget: (_, __, ___) => Container(
          color: Colors.grey.shade200,
          child: const Icon(Icons.image_not_supported, color: Colors.grey),
        ),
      );
    }
    return Image.asset(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: Colors.grey.shade200,
        child: const Icon(Icons.image_not_supported, color: Colors.grey),
      ),
    );
  }
}
