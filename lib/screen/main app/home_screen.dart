import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/screen/category_drawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../controllers/wishlist_controller.dart';
import '../../models/product_model.dart';
import '../../utils/app_textstyle.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pc = Get.find<ProductController>();
    final cart = Get.find<CartController>();
    final auth = Get.find<AuthController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: const CategoryDrawer(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  // Menu button → opens the category drawer
                  Builder(
                    builder: (ctx) => GestureDetector(
                      onTap: () => Scaffold.of(ctx).openDrawer(),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[850] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.menu_rounded,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Theme.of(
                      context,
                    ).primaryColor.withOpacity(0.15),
                    child: Text(
                      auth.user?.name.isNotEmpty == true
                          ? auth.user!.name[0].toUpperCase()
                          : 'G',
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(
                          AppTextstyle.h3,
                          FontWeight.bold,
                        ),
                        Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${auth.user?.name.split(' ').first ?? 'Guest'} 👋',
                          style: AppTextstyle.withColor(
                            AppTextstyle.bodymedium,
                            isDark ? Colors.grey[400]! : Colors.grey[600]!,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Find your style today',
                          style: AppTextstyle.withColor(
                            AppTextstyle.withWeight(
                              AppTextstyle.bodymedium,
                              FontWeight.w600,
                            ),
                            isDark ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GetBuilder<ThemeController>(
                    builder: (tc) => IconButton(
                      onPressed: tc.toggleTheme,
                      icon: Icon(
                        tc.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () => Get.to(() => const CartScreen()),
                        icon: Icon(
                          Icons.shopping_bag_outlined,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Obx(
                        () => cart.itemCount > 0
                            ? Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${cart.itemCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Search ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                onChanged: pc.setSearch,
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  hintStyle: AppTextstyle.withColor(
                    AppTextstyle.bodymedium,
                    isDark ? Colors.grey[400]! : Colors.grey[500]!,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: isDark ? Colors.grey[400] : Colors.grey[500],
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[850] : Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

            // ── Active filter chip ───────────────────────────────────────
            Obx(() {
              final main = pc.selectedCategory.value;
              final sub = pc.selectedSubCategory.value;
              final type = pc.selectedType.value;
              if (main == 'All') return const SizedBox(height: 4);

              final parts = [
                main,
                if (sub.isNotEmpty) sub,
                if (type.isNotEmpty) type,
              ];

              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (int i = 0; i < parts.length; i++) ...[
                              if (i != 0)
                                Icon(
                                  Icons.chevron_right,
                                  size: 16,
                                  color: isDark
                                      ? Colors.grey[500]
                                      : Colors.grey[400],
                                ),
                              Text(
                                parts[i],
                                style: AppTextstyle.withColor(
                                  AppTextstyle.withWeight(
                                    AppTextstyle.bodysmall,
                                    i == parts.length - 1
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                  i == parts.length - 1
                                      ? Theme.of(context).primaryColor
                                      : (isDark
                                            ? Colors.grey[400]!
                                            : Colors.grey[600]!),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => pc.setCategory('All'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[850] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.close,
                              size: 14,
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Clear',
                              style: AppTextstyle.withColor(
                                AppTextstyle.bodysmall,
                                isDark ? Colors.grey[400]! : Colors.grey[600]!,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            // ── Sale Banner ───────────────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).primaryColor,
                    Theme.of(context).primaryColor.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Special Sale 🎉',
                          style: AppTextstyle.withColor(
                            AppTextstyle.withWeight(
                              AppTextstyle.h3,
                              FontWeight.bold,
                            ),
                            Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Up to 40% off on selected items',
                          style: AppTextstyle.withColor(
                            AppTextstyle.bodysmall,
                            Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                    ),
                    child: Text(
                      'Shop Now',
                      style: AppTextstyle.withWeight(
                        AppTextstyle.buttonmedium,
                        FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Products label ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Popular Products',
                    style: AppTextstyle.withColor(
                      AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                      isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  Obx(
                    () => Text(
                      '${pc.filteredProducts.length} items',
                      style: AppTextstyle.withColor(
                        AppTextstyle.bodysmall,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Products grid ─────────────────────────────────────────
            Expanded(
              child: Obx(() {
                if (pc.filteredProducts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: isDark ? Colors.grey[600] : Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No products found',
                          style: AppTextstyle.withColor(
                            AppTextstyle.h3,
                            isDark ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.62,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: pc.filteredProducts.length,
                  itemBuilder: (ctx, i) =>
                      _ProductCard(product: pc.filteredProducts[i]),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Product card ──────────────────────────────────────────────────────────────
class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wishlist = Get.find<WishlistController>();
    final cart = Get.find<CartController>();
    final p = product;

    return GestureDetector(
      onTap: () => Get.to(() => ProductDetailScreen(product: p)),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.25)
                  : Colors.grey.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                    child: p.imageurl.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: p.imageurl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.image_not_supported),
                            ),
                          )
                        : Image.asset(
                            p.imageurl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.image_not_supported),
                            ),
                          ),
                  ),
                ),
                if (p.oldprice != null)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${p.discountPercent}% OFF',
                        style: AppTextstyle.withColor(
                          AppTextstyle.withWeight(
                            AppTextstyle.bodysmall,
                            FontWeight.bold,
                          ),
                          Colors.white,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: Obx(
                    () => GestureDetector(
                      onTap: () => wishlist.toggleFavorite(p),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          wishlist.isFavorite(p.id)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: wishlist.isFavorite(p.id)
                              ? Colors.red
                              : Colors.grey[600],
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                if (p.stock == 0)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      child: Container(
                        color: Colors.black.withOpacity(0.45),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Out of Stock',
                              style: AppTextstyle.withColor(
                                AppTextstyle.bodysmall,
                                Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      p.name,
                      style: AppTextstyle.withColor(
                        AppTextstyle.withWeight(
                          AppTextstyle.bodysmall,
                          FontWeight.w600,
                        ),
                        isDark ? Colors.white : Colors.black,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rs ${p.price.toStringAsFixed(0)}',
                                style: AppTextstyle.withColor(
                                  AppTextstyle.withWeight(
                                    AppTextstyle.bodysmall,
                                    FontWeight.bold,
                                  ),
                                  Theme.of(context).primaryColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (p.oldprice != null)
                                Text(
                                  'Rs ${p.oldprice!.toStringAsFixed(0)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      AppTextstyle.withColor(
                                        AppTextstyle.bodysmall,
                                        isDark
                                            ? Colors.grey[500]!
                                            : Colors.grey[400]!,
                                      ).copyWith(
                                        decoration: TextDecoration.lineThrough,
                                        fontSize: 10,
                                      ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Obx(() {
                          final inCart = cart.isInCart(p.id);
                          return GestureDetector(
                            onTap: p.stock == 0 || inCart
                                ? null
                                : () => cart.addToCart(p),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: p.stock == 0
                                    ? Colors.grey
                                    : (inCart
                                          ? Colors.green
                                          : Theme.of(context).primaryColor),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                inCart ? Icons.check : Icons.add,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          );
                        }),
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
}
