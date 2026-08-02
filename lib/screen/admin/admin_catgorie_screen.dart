import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/category_controller.dart';
import '../../models/category_model.dart';
import '../../utils/app_textstyle.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  // Subcategory ids whose "types" list is currently expanded
  final Set<String> _expandedSubs = {};

  // Common emoji options for quick picking
  static const _emojiOptions = [
    '👔',
    '👗',
    '👟',
    '👠',
    '🥿',
    '⌚',
    '👜',
    '👛',
    '💄',
    '💍',
    '🧥',
    '🧒',
    '🧑',
    '🎒',
    '🧸',
    '⚽',
    '🕶️',
    '🛍️',
    '🏷️',
    '💅',
    '👒',
    '🧣',
    '🧤',
    '👑',
    '💎',
    '🧴',
    '🪮',
    '🛒',
    '🎽',
    '👕',
    '👖',
    '🩳',
    '👞',
    '🥾',
    '👡',
    '🩴',
    '🧦',
    '🎩',
    '🥻',
    '👘',
  ];

  @override
  Widget build(BuildContext context) {
    final cc = Get.find<CategoryController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Categories',
          style: AppTextstyle.withColor(
            AppTextstyle.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              await cc.syncDefaults();
              Get.snackbar(
                'Synced',
                'Missing default subcategories/types added (if any)',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            icon: Icon(Icons.sync, color: isDark ? Colors.white : Colors.black),
            tooltip: 'Sync Default Categories',
          ),
          IconButton(
            onPressed: () => _showCategoryForm(context, cc),
            icon: Icon(Icons.add, color: isDark ? Colors.white : Colors.black),
            tooltip: 'Add Category',
          ),
        ],
      ),
      body: Obx(() {
        if (cc.categories.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.category_outlined,
                  size: 64,
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No categories yet',
                  style: AppTextstyle.withColor(
                    AppTextstyle.h3,
                    isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap + to add or seed defaults',
                  style: AppTextstyle.withColor(
                    AppTextstyle.bodysmall,
                    isDark ? Colors.grey[400]! : Colors.grey[600]!,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () async {
                    await cc.seedDefaults();
                    Get.snackbar(
                      'Done',
                      'Default categories seeded',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                  icon: const Icon(Icons.auto_fix_high),
                  label: const Text('Seed Defaults'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: cc.categories.length,
          itemBuilder: (_, i) =>
              _categoryCard(context, isDark, cc.categories[i], cc),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCategoryForm(context, cc),
        backgroundColor: Theme.of(context).primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Add Category',
          style: AppTextstyle.withColor(
            AppTextstyle.buttonmedium,
            Colors.white,
          ),
        ),
      ),
    );
  }

  // ── Category card (expandable to show subcategories) ─────────────────────
  Widget _categoryCard(
    BuildContext context,
    bool isDark,
    CategoryModel cat,
    CategoryController cc,
  ) {
    final subs = cc.subsForParent(cat.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(cat.icon, style: const TextStyle(fontSize: 22)),
            ),
          ),
          title: Text(
            cat.name,
            style: AppTextstyle.withColor(
              AppTextstyle.withWeight(AppTextstyle.bodymedium, FontWeight.w600),
              isDark ? Colors.white : Colors.black,
            ),
          ),
          subtitle: Text(
            '${subs.length} subcategories',
            style: AppTextstyle.withColor(
              AppTextstyle.bodysmall,
              isDark ? Colors.grey[400]! : Colors.grey[500]!,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => _showCategoryForm(context, cc, cat: cat),
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                ),
              ),
              IconButton(
                onPressed: () => _confirmDeleteCat(context, cat, cc),
                icon: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: Colors.red.shade400,
                ),
              ),
            ],
          ),
          children: [
            // Subcategory list
            Obx(() {
              final liveSubs = cc.subsForParent(cat.id);
              return Column(
                children: [
                  ...liveSubs.map(
                    (sub) => _subCard(context, isDark, sub, cat, cc),
                  ),
                  // Add subcategory button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: OutlinedButton.icon(
                      onPressed: () => _showSubForm(context, cc, cat),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Subcategory'),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Theme.of(context).primaryColor),
                        foregroundColor: Theme.of(context).primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  // ── Subcategory card (expandable to show types) ───────────────────────────
  Widget _subCard(
    BuildContext context,
    bool isDark,
    SubCategoryModel sub,
    CategoryModel parent,
    CategoryController cc,
  ) {
    return Obx(() {
      final types = cc.typesForParent(sub.id);
      final expanded = _expandedSubs.contains(sub.id);

      return Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.grey[50],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
          ),
        ),
        child: Column(
          children: [
            // ── Subcategory header row ───────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Text(sub.icon, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sub.name,
                          style: AppTextstyle.withColor(
                            AppTextstyle.bodymedium,
                            isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        if (types.isNotEmpty)
                          Text(
                            '${types.length} types',
                            style: AppTextstyle.withColor(
                              AppTextstyle.bodysmall,
                              isDark ? Colors.grey[500]! : Colors.grey[500]!,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        _showSubForm(context, cc, parent, sub: sub),
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => _confirmDeleteSub(context, sub, cc),
                    icon: Icon(
                      Icons.delete_outline,
                      size: 16,
                      color: Colors.red.shade400,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        if (expanded) {
                          _expandedSubs.remove(sub.id);
                        } else {
                          _expandedSubs.add(sub.id);
                        }
                      });
                    },
                    child: Icon(
                      expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 20,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // ── Types list ───────────────────────────────────────────
            if (expanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: Column(
                  children: [
                    ...types.map((t) => _typeTile(context, isDark, t, sub, cc)),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => _showTypeForm(context, cc, sub),
                        icon: const Icon(Icons.add, size: 14),
                        label: const Text('Add Type'),
                        style: TextButton.styleFrom(
                          foregroundColor: Theme.of(context).primaryColor,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }

  // ── Type tile ──────────────────────────────────────────────────────────────
  Widget _typeTile(
    BuildContext context,
    bool isDark,
    TypeModel type,
    SubCategoryModel sub,
    CategoryController cc,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
        ),
      ),
      child: Row(
        children: [
          Text(type.icon, style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              type.name,
              style: AppTextstyle.withColor(
                AppTextstyle.bodysmall,
                isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _showTypeForm(context, cc, sub, type: type),
            child: Icon(
              Icons.edit_outlined,
              size: 14,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _confirmDeleteType(context, type, cc),
            child: Icon(
              Icons.delete_outline,
              size: 14,
              color: Colors.red.shade400,
            ),
          ),
        ],
      ),
    );
  }

  // ── Add/Edit Category form ────────────────────────────────────────────────
  void _showCategoryForm(
    BuildContext context,
    CategoryController cc, {
    CategoryModel? cat,
  }) {
    final nameCtrl = TextEditingController(text: cat?.name ?? '');
    final selectedEmoji = (cat?.icon ?? '🛍️').obs;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    cat == null ? 'Add Category' : 'Edit Category',
                    style: AppTextstyle.withColor(
                      AppTextstyle.withWeight(AppTextstyle.h3, FontWeight.bold),
                      isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Icon preview
              Obx(
                () => Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        selectedEmoji.value,
                        style: const TextStyle(fontSize: 36),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Emoji grid
              Text(
                'Pick Icon',
                style: AppTextstyle.withColor(
                  AppTextstyle.withWeight(
                    AppTextstyle.bodysmall,
                    FontWeight.w600,
                  ),
                  isDark ? Colors.grey[300]! : Colors.grey[600]!,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _emojiOptions.map((e) {
                    final picked = selectedEmoji.value == e;
                    return GestureDetector(
                      onTap: () => selectedEmoji.value = e,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: picked
                              ? Theme.of(context).primaryColor.withOpacity(0.2)
                              : (isDark ? Colors.grey[800] : Colors.grey[100]),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: picked
                                ? Theme.of(context).primaryColor
                                : Colors.transparent,
                          ),
                        ),
                        child: Center(
                          child: Text(e, style: const TextStyle(fontSize: 20)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Name field
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Category Name *',
                  prefixIcon: const Icon(Icons.label_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: cc.isLoading.value
                        ? null
                        : () async {
                            final name = nameCtrl.text.trim();
                            if (name.isEmpty) {
                              Get.snackbar(
                                'Error',
                                'Name is required',
                                snackPosition: SnackPosition.BOTTOM,
                              );
                              return;
                            }
                            bool ok;
                            if (cat == null) {
                              ok = await cc.addCategory(
                                name: name,
                                icon: selectedEmoji.value,
                              );
                            } else {
                              ok = await cc.updateCategory(
                                cat.id,
                                name,
                                selectedEmoji.value,
                              );
                            }
                            if (ok) Get.back();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: cc.isLoading.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            cat == null ? 'Add Category' : 'Save',
                            style: AppTextstyle.withColor(
                              AppTextstyle.buttonmedium,
                              Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Add/Edit Subcategory form ─────────────────────────────────────────────
  void _showSubForm(
    BuildContext context,
    CategoryController cc,
    CategoryModel parent, {
    SubCategoryModel? sub,
  }) {
    final nameCtrl = TextEditingController(text: sub?.name ?? '');
    final selectedEmoji = (sub?.icon ?? '🏷️').obs;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sub == null ? 'Add Subcategory' : 'Edit Subcategory',
                        style: AppTextstyle.withColor(
                          AppTextstyle.withWeight(
                            AppTextstyle.h3,
                            FontWeight.bold,
                          ),
                          isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        'Under: ${parent.icon} ${parent.name}',
                        style: AppTextstyle.withColor(
                          AppTextstyle.bodysmall,
                          Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Icon preview
              Obx(
                () => Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        selectedEmoji.value,
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Emoji grid
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _emojiOptions.map((e) {
                    final picked = selectedEmoji.value == e;
                    return GestureDetector(
                      onTap: () => selectedEmoji.value = e,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: picked
                              ? Theme.of(context).primaryColor.withOpacity(0.2)
                              : (isDark ? Colors.grey[800] : Colors.grey[100]),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: picked
                                ? Theme.of(context).primaryColor
                                : Colors.transparent,
                          ),
                        ),
                        child: Center(
                          child: Text(e, style: const TextStyle(fontSize: 18)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Subcategory Name *',
                  prefixIcon: const Icon(Icons.label_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: cc.isLoading.value
                        ? null
                        : () async {
                            final name = nameCtrl.text.trim();
                            if (name.isEmpty) {
                              Get.snackbar(
                                'Error',
                                'Name is required',
                                snackPosition: SnackPosition.BOTTOM,
                              );
                              return;
                            }
                            bool ok;
                            if (sub == null) {
                              ok = await cc.addSubCategory(
                                parentId: parent.id,
                                name: name,
                                icon: selectedEmoji.value,
                              );
                            } else {
                              ok = await cc.updateSubCategory(
                                sub.id,
                                name,
                                selectedEmoji.value,
                              );
                            }
                            if (ok) Get.back();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: cc.isLoading.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            sub == null ? 'Add Subcategory' : 'Save Changes',
                            style: AppTextstyle.withColor(
                              AppTextstyle.buttonmedium,
                              Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Add/Edit Type form (3rd level) ────────────────────────────────────────
  void _showTypeForm(
    BuildContext context,
    CategoryController cc,
    SubCategoryModel parent, {
    TypeModel? type,
  }) {
    final nameCtrl = TextEditingController(text: type?.name ?? '');
    final selectedEmoji = (type?.icon ?? '🏷️').obs;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type == null ? 'Add Type' : 'Edit Type',
                        style: AppTextstyle.withColor(
                          AppTextstyle.withWeight(
                            AppTextstyle.h3,
                            FontWeight.bold,
                          ),
                          isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        'Under: ${parent.icon} ${parent.name}',
                        style: AppTextstyle.withColor(
                          AppTextstyle.bodysmall,
                          Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Icon preview
              Obx(
                () => Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        selectedEmoji.value,
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Emoji grid
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _emojiOptions.map((e) {
                    final picked = selectedEmoji.value == e;
                    return GestureDetector(
                      onTap: () => selectedEmoji.value = e,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: picked
                              ? Theme.of(context).primaryColor.withOpacity(0.2)
                              : (isDark ? Colors.grey[800] : Colors.grey[100]),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: picked
                                ? Theme.of(context).primaryColor
                                : Colors.transparent,
                          ),
                        ),
                        child: Center(
                          child: Text(e, style: const TextStyle(fontSize: 18)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Type Name * (e.g. Shirts, Pants, Nike)',
                  prefixIcon: const Icon(Icons.label_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: cc.isLoading.value
                        ? null
                        : () async {
                            final name = nameCtrl.text.trim();
                            if (name.isEmpty) {
                              Get.snackbar(
                                'Error',
                                'Name is required',
                                snackPosition: SnackPosition.BOTTOM,
                              );
                              return;
                            }
                            bool ok;
                            if (type == null) {
                              ok = await cc.addType(
                                parentId: parent.id,
                                name: name,
                                icon: selectedEmoji.value,
                              );
                            } else {
                              ok = await cc.updateType(
                                type.id,
                                name,
                                selectedEmoji.value,
                              );
                            }
                            if (ok) Get.back();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: cc.isLoading.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            type == null ? 'Add Type' : 'Save Changes',
                            style: AppTextstyle.withColor(
                              AppTextstyle.buttonmedium,
                              Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDeleteCat(
    BuildContext context,
    CategoryModel cat,
    CategoryController cc,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Category'),
        content: Text(
          'Delete "${cat.name}" and ALL its subcategories and types? This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              cc.deleteCategory(cat.id);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSub(
    BuildContext context,
    SubCategoryModel sub,
    CategoryController cc,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Subcategory'),
        content: Text('Delete "${sub.name}" and all its types?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              cc.deleteSubCategory(sub.id);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteType(
    BuildContext context,
    TypeModel type,
    CategoryController cc,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Type'),
        content: Text('Delete "${type.name}"?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              cc.deleteType(type.id);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
