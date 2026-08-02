import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/category_controller.dart';
import '../controllers/product_controller.dart';
import '../models/category_model.dart';
import '../utils/app_textstyle.dart';

/// Sidebar drawer for browsing Categories → Subcategories → Types.
/// Tapping any level filters the product grid and closes the drawer.
class CategoryDrawer extends StatefulWidget {
  const CategoryDrawer({super.key});

  @override
  State<CategoryDrawer> createState() => _CategoryDrawerState();
}

class _CategoryDrawerState extends State<CategoryDrawer> {
  final Set<String> _expandedCats = {};
  final Set<String> _expandedSubs = {};

  @override
  Widget build(BuildContext context) {
    final cc = Get.find<CategoryController>();
    final pc = Get.find<ProductController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.storefront_rounded,
                      color: primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Browse',
                    style: AppTextstyle.withColor(
                      AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                      isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: isDark ? Colors.grey[800] : Colors.grey[200],
            ),

            Expanded(
              child: Obx(() {
                final cats = cc.categories;
                return ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    // ── All products ───────────────────────────────
                    _rowTile(
                      context: context,
                      label: 'All Products',
                      isSelected: pc.selectedCategory.value == 'All',
                      isDark: isDark,
                      primary: primary,
                      onTap: () {
                        pc.setCategory('All');
                        Navigator.pop(context);
                      },
                    ),
                    const SizedBox(height: 4),

                    // ── Categories ─────────────────────────────────
                    ...cats.map(
                      (cat) =>
                          _categoryTile(context, cat, cc, pc, isDark, primary),
                    ),

                    const SizedBox(height: 24),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ── Main category row + expandable subcategories ─────────────────────────
  Widget _categoryTile(
    BuildContext context,
    CategoryModel cat,
    CategoryController cc,
    ProductController pc,
    bool isDark,
    Color primary,
  ) {
    final expanded = _expandedCats.contains(cat.id);
    final subs = cc.subsForParent(cat.id);
    final isSelected =
        pc.selectedCategory.value == cat.name &&
        pc.selectedSubCategory.value.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rowTile(
          context: context,
          label: cat.name,
          isSelected: isSelected,
          isDark: isDark,
          primary: primary,
          onTap: () {
            pc.setCategory(cat.name);
            Navigator.pop(context);
          },
          trailing: subs.isEmpty
              ? null
              : IconButton(
                  icon: Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  onPressed: () {
                    setState(() {
                      if (expanded) {
                        _expandedCats.remove(cat.id);
                      } else {
                        _expandedCats.add(cat.id);
                      }
                    });
                  },
                ),
        ),

        // ── Subcategories ────────────────────────────────────────────
        if (expanded)
          ...subs.map(
            (sub) =>
                _subCategoryTile(context, cat, sub, cc, pc, isDark, primary),
          ),
      ],
    );
  }

  // ── Subcategory row + expandable types ────────────────────────────────────
  Widget _subCategoryTile(
    BuildContext context,
    CategoryModel parentCat,
    SubCategoryModel sub,
    CategoryController cc,
    ProductController pc,
    bool isDark,
    Color primary,
  ) {
    final expanded = _expandedSubs.contains(sub.id);
    final types = cc.typesForParent(sub.id);
    final isSelected =
        pc.selectedCategory.value == parentCat.name &&
        pc.selectedSubCategory.value == sub.name &&
        pc.selectedType.value.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rowTile(
          context: context,
          label: sub.name,
          isSelected: isSelected,
          isDark: isDark,
          primary: primary,
          indent: 1,
          onTap: () {
            pc.setCategory(parentCat.name);
            pc.setSubCategory(sub.name);
            Navigator.pop(context);
          },
          trailing: types.isEmpty
              ? null
              : IconButton(
                  icon: Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 20,
                    color: isDark ? Colors.grey[500] : Colors.grey[500],
                  ),
                  onPressed: () {
                    setState(() {
                      if (expanded) {
                        _expandedSubs.remove(sub.id);
                      } else {
                        _expandedSubs.add(sub.id);
                      }
                    });
                  },
                ),
        ),

        // ── Types ─────────────────────────────────────────────────────
        if (expanded)
          ...types.map((type) {
            final typeSelected =
                pc.selectedCategory.value == parentCat.name &&
                pc.selectedSubCategory.value == sub.name &&
                pc.selectedType.value == type.name;

            return _rowTile(
              context: context,
              label: type.name,
              isSelected: typeSelected,
              isDark: isDark,
              primary: primary,
              indent: 2,
              onTap: () {
                pc.setCategory(parentCat.name);
                pc.setSubCategory(sub.name);
                pc.setType(type.name);
                Navigator.pop(context);
              },
            );
          }),
      ],
    );
  }

  // ── Shared row widget ─────────────────────────────────────────────────────
  Widget _rowTile({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required bool isDark,
    required Color primary,
    required VoidCallback onTap,
    int indent = 0,
    Widget? trailing,
  }) {
    return Material(
      color: isSelected ? primary.withOpacity(0.1) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20 + (indent * 22), 10, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextstyle.withColor(
                    AppTextstyle.withWeight(
                      AppTextstyle.bodymedium,
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    isSelected
                        ? primary
                        : (isDark ? Colors.grey[300]! : Colors.grey[800]!),
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }
}
