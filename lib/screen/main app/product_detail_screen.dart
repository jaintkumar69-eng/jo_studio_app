import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../models/product_model.dart';
import '../../utils/app_textstyle.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String _selectedSize = 'M';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cart = Get.find<CartController>();
    final wishlist = Get.find<WishlistController>();
    final p = widget.product;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // ─── App Bar with image ──────────────────────────────────────
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            leading: IconButton(
              onPressed: () => Get.back(),
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 18),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => Share.share('${p.name}\n\n${p.description}'),
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.share_outlined,
                      color: Colors.white, size: 18),
                ),
              ),
              Obx(() => IconButton(
                    onPressed: () => wishlist.toggleFavorite(p),
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.35),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        wishlist.isFavorite(p.id)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: wishlist.isFavorite(p.id)
                            ? Colors.red
                            : Colors.white,
                        size: 18,
                      ),
                    ),
                  )),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: p.imageurl.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: p.imageurl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: Colors.grey.shade200,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image_not_supported, size: 64),
                      ),
                    )
                  : Image.asset(
                      p.imageurl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image_not_supported, size: 64),
                      ),
                    ),
            ),
          ),

          // ─── Product Details ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        p.category,
                        style: AppTextstyle.withColor(
                            AppTextstyle.bodysmall,
                            Theme.of(context).primaryColor),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Name
                    Text(
                      p.name,
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(AppTextstyle.h1, FontWeight.bold),
                        isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Price row
                    Row(
                      children: [
                        Text(
                          'Rs ${p.price.toStringAsFixed(0)}',
                          style: AppTextstyle.withColor(
                            AppTextstyle.withWeight(
                                AppTextstyle.h2, FontWeight.bold),
                            Theme.of(context).primaryColor,
                          ),
                        ),
                        if (p.oldprice != null) ...[
                          const SizedBox(width: 10),
                          Text(
                            'Rs ${p.oldprice!.toStringAsFixed(0)}',
                            style: AppTextstyle.withColor(
                              AppTextstyle.bodymedium,
                              isDark ? Colors.grey[500]! : Colors.grey[400]!,
                            ).copyWith(decoration: TextDecoration.lineThrough),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${p.discountPercent}% OFF',
                              style: AppTextstyle.withColor(
                                  AppTextstyle.withWeight(
                                      AppTextstyle.bodysmall, FontWeight.bold),
                                  Colors.green),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Stock
                    Row(children: [
                      Icon(
                        p.stock > 0
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        size: 16,
                        color: p.stock > 0 ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        p.stock > 0
                            ? 'In Stock (${p.stock} left)'
                            : 'Out of Stock',
                        style: AppTextstyle.withColor(
                            AppTextstyle.bodysmall,
                            p.stock > 0 ? Colors.green : Colors.red),
                      ),
                    ]),

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Size selector
                    Text(
                      'Select Size',
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                        isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      children: p.sizes.map((size) {
                        final selected = _selectedSize == size;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedSize = size),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: selected
                                  ? Theme.of(context).primaryColor
                                  : (isDark
                                      ? Colors.grey[800]
                                      : Colors.grey[100]),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? Theme.of(context).primaryColor
                                    : (isDark
                                        ? Colors.grey[600]!
                                        : Colors.grey[300]!),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                size,
                                style: AppTextstyle.withColor(
                                  AppTextstyle.withWeight(
                                      AppTextstyle.bodymedium, FontWeight.w600),
                                  selected
                                      ? Colors.white
                                      : (isDark
                                          ? Colors.grey[300]!
                                          : Colors.grey[700]!),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Description
                    Text(
                      'Description',
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                        isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p.description,
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodymedium,
                        isDark ? Colors.grey[300]! : Colors.grey[700]!,
                      ),
                    ),

                    const SizedBox(height: 100), // space for bottom bar
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // ─── Bottom Action Bar ──────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Wishlist button
            Obx(() => GestureDetector(
                  onTap: () => wishlist.toggleFavorite(p),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: wishlist.isFavorite(p.id)
                            ? Colors.red
                            : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      wishlist.isFavorite(p.id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: wishlist.isFavorite(p.id)
                          ? Colors.red
                          : (isDark ? Colors.grey[400] : Colors.grey[600]),
                    ),
                  ),
                )),
            const SizedBox(width: 12),

            // Add to Cart
            Expanded(
              child: Obx(() {
                final inCart = cart.isInCart(p.id);
                return ElevatedButton(
                  onPressed: p.stock == 0 || inCart
                      ? null
                      : () => cart.addToCart(p, size: _selectedSize),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: inCart
                        ? Colors.grey
                        : Theme.of(context).primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    p.stock == 0
                        ? 'Out of Stock'
                        : inCart
                            ? 'Added to Cart ✓'
                            : 'Add to Cart',
                    style: AppTextstyle.withColor(
                        AppTextstyle.buttonmedium, Colors.white),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
