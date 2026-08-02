import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/screen/main%20app/product_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../models/product_model.dart';
import '../../utils/app_textstyle.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final WishlistController wishlist = Get.find<WishlistController>();
    final CartController cart = Get.find<CartController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'My Wishlist',
          style: AppTextstyle.withColor(
            AppTextstyle.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
        actions: [
          Obx(
            () => wishlist.wishlistItems.isNotEmpty
                ? TextButton(
                    onPressed: () => _confirmClearAll(context, wishlist),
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
        () => wishlist.wishlistItems.isEmpty
            ? _buildEmptyState(context, isDark)
            : Column(
                children: [
                  // Summary bar
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    color: Theme.of(context).primaryColor.withOpacity(0.07),
                    child: Text(
                      '${wishlist.wishlistItems.length} saved item${wishlist.wishlistItems.length > 1 ? 's' : ''}',
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodysmall,
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: wishlist.wishlistItems.length,
                      itemBuilder: (context, index) => _buildWishlistItem(
                        context,
                        isDark,
                        wishlist.wishlistItems[index],
                        wishlist,
                        cart,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildWishlistItem(
    BuildContext context,
    bool isDark,
    Product product,
    WishlistController wishlist,
    CartController cart,
  ) {
    return GestureDetector(
      onTap: () => Get.to(() => ProductDetailScreen(product: product)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
              child: SizedBox(
                width: 110,
                height: 120,
                child: product.imageurl.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: product.imageurl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            Container(color: Colors.grey.shade200),
                        errorWidget: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      )
                    : Image.asset(
                        product.imageurl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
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
                        // Filled heart to remove
                        IconButton(
                          onPressed: () => wishlist.toggleFavorite(product),
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),

                    Text(
                      product.category,
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodysmall,
                        isDark ? Colors.grey[400]! : Colors.grey[500]!,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Prices
                    Row(
                      children: [
                        Text(
                          'Rs ${product.price.toStringAsFixed(0)}',
                          style: AppTextstyle.withColor(
                            AppTextstyle.withWeight(
                              AppTextstyle.h3,
                              FontWeight.bold,
                            ),
                            Theme.of(context).primaryColor,
                          ),
                        ),
                        if (product.oldprice != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            'Rs ${product.oldprice!.toStringAsFixed(0)}',
                            style: AppTextstyle.withColor(
                              AppTextstyle.bodysmall,
                              isDark ? Colors.grey[500]! : Colors.grey[400]!,
                            ).copyWith(decoration: TextDecoration.lineThrough),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${product.discountPercent}% off',
                              style: AppTextstyle.withColor(
                                AppTextstyle.bodysmall,
                                Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 10),
                    // Add to Cart button
                    SizedBox(
                      width: double.infinity,
                      child: Obx(
                        () => ElevatedButton.icon(
                          onPressed: cart.isInCart(product.id)
                              ? null
                              : () {
                                  cart.addToCart(product);
                                },
                          icon: Icon(
                            cart.isInCart(product.id)
                                ? Icons.check
                                : Icons.shopping_cart_outlined,
                            size: 16,
                          ),
                          label: Text(
                            cart.isInCart(product.id)
                                ? 'In Cart'
                                : 'Add to Cart',
                            style: AppTextstyle.withColor(
                              AppTextstyle.buttonmedium,
                              Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cart.isInCart(product.id)
                                ? Colors.grey
                                : Theme.of(context).primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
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

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.favorite_border,
              size: 68,
              color: Colors.red.shade300,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Your wishlist is empty',
            style: AppTextstyle.withColor(
              AppTextstyle.h2,
              isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Save items you love by tapping the ♥ icon',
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
              'Explore Products',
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

  void _confirmClearAll(BuildContext context, WishlistController wishlist) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear Wishlist'),
        content: const Text('Remove all saved items?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              wishlist.clearAll();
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
