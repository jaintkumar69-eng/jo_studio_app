import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/product_controller.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../utils/app_textstyle.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pc = Get.find<ProductController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Products',
          style: AppTextstyle.withColor(
            AppTextstyle.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: pc.setSearch,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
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
          ),
          Expanded(
            child: Obx(() {
              if (pc.filteredProducts.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 64,
                        color: isDark ? Colors.grey[600] : Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No products yet',
                        style: AppTextstyle.withColor(
                          AppTextstyle.h3,
                          isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap + to add your first product',
                        style: AppTextstyle.withColor(
                          AppTextstyle.bodysmall,
                          isDark ? Colors.grey[400]! : Colors.grey[600]!,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: pc.filteredProducts.length,
                itemBuilder: (ctx, i) =>
                    _productTile(context, isDark, pc.filteredProducts[i], pc),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductForm(context, pc),
        backgroundColor: Theme.of(context).primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Add Product',
          style: AppTextstyle.withColor(
            AppTextstyle.buttonmedium,
            Colors.white,
          ),
        ),
      ),
    );
  }

  // ── Product tile ──────────────────────────────────────────────────────────
  Widget _productTile(
    BuildContext context,
    bool isDark,
    Product product,
    ProductController pc,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 64,
            height: 64,
            child:
                product.imageurl.isNotEmpty &&
                    product.imageurl.startsWith('http')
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
                : Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image_not_supported),
                  ),
          ),
        ),
        title: Text(
          product.name,
          style: AppTextstyle.withColor(
            AppTextstyle.withWeight(AppTextstyle.bodymedium, FontWeight.w600),
            isDark ? Colors.white : Colors.black,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              [
                product.category,
                if (product.subCategory.isNotEmpty) product.subCategory,
                if (product.type.isNotEmpty) product.type,
              ].join(' › '),
              style: AppTextstyle.withColor(
                AppTextstyle.bodysmall,
                isDark ? Colors.grey[400]! : Colors.grey[600]!,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  'Rs ${product.price.toStringAsFixed(0)}',
                  style: AppTextstyle.withColor(
                    AppTextstyle.withWeight(
                      AppTextstyle.bodysmall,
                      FontWeight.bold,
                    ),
                    Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: product.stock > 0
                        ? Colors.green.withOpacity(0.12)
                        : Colors.red.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    product.stock > 0
                        ? 'Stock: ${product.stock}'
                        : 'Out of Stock',
                    style: AppTextstyle.withColor(
                      AppTextstyle.bodysmall,
                      product.stock > 0 ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _showProductForm(context, pc, product: product),
              icon: Icon(
                Icons.edit_outlined,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
                size: 20,
              ),
            ),
            IconButton(
              onPressed: () => _confirmDelete(context, product, pc),
              icon: Icon(
                Icons.delete_outline,
                color: Colors.red.shade400,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Add / Edit form ───────────────────────────────────────────────────────
  void _showProductForm(
    BuildContext context,
    ProductController pc, {
    Product? product,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cc = Get.find<CategoryController>();

    final nameCtrl = TextEditingController(text: product?.name ?? '');
    final priceCtrl = TextEditingController(
      text: product != null ? product.price.toString() : '',
    );
    final oldPriceCtrl = TextEditingController(
      text: product?.oldprice?.toString() ?? '',
    );
    final stockCtrl = TextEditingController(
      text: product != null ? product.stock.toString() : '0',
    );
    final descCtrl = TextEditingController(text: product?.description ?? '');
    final formKey = GlobalKey<FormState>();
    File? selectedImage;

    // ── Pre-select category/subcategory/type when editing ──────────────────
    CategoryModel? initialCat;
    SubCategoryModel? initialSub;
    TypeModel? initialType;

    if (product != null) {
      initialCat = cc.categories.firstWhereOrNull(
        (c) =>
            c.name.trim().toLowerCase() ==
            product.category.trim().toLowerCase(),
      );
      if (initialCat != null && product.subCategory.isNotEmpty) {
        initialSub = cc
            .subsForParent(initialCat.id)
            .firstWhereOrNull(
              (s) =>
                  s.name.trim().toLowerCase() ==
                  product.subCategory.trim().toLowerCase(),
            );
      }
      if (initialSub != null && product.type.isNotEmpty) {
        initialType = cc
            .typesForParent(initialSub.id)
            .firstWhereOrNull(
              (t) =>
                  t.name.trim().toLowerCase() ==
                  product.type.trim().toLowerCase(),
            );
      }
    }

    final selectedCat = Rxn<CategoryModel>(initialCat);
    final selectedSub = Rxn<SubCategoryModel>(initialSub);
    final selectedType = Rxn<TypeModel>(initialType);

    // ── Manual ("type new") mode flags ──────────────────────────────────────
    final catManual = RxBool(initialCat == null);
    final subManual = RxBool(
      initialSub == null &&
          (initialCat == null ||
              (product?.subCategory.isNotEmpty ?? false) ||
              cc.subsForParent(initialCat.id).isEmpty),
    );
    final typeManual = RxBool(
      initialType == null &&
          (initialSub == null ||
              (product?.type.isNotEmpty ?? false) ||
              cc.typesForParent(initialSub.id).isEmpty),
    );

    final catManualCtrl = TextEditingController(
      text: initialCat == null ? (product?.category ?? '') : '',
    );
    final subManualCtrl = TextEditingController(
      text: initialSub == null ? (product?.subCategory ?? '') : '',
    );
    final typeManualCtrl = TextEditingController(
      text: initialType == null ? (product?.type ?? '') : '',
    );

    // ── Icon chosen for newly-created category/subcategory/type ────────────
    final catIcon = RxString(initialCat?.icon ?? '🛍️');
    final subIcon = RxString(initialSub?.icon ?? '🏷️');
    final typeIcon = RxString(initialType?.icon ?? '🏷️');

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.all(16),
        child: StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> pickImage() async {
              final picker = ImagePicker();
              final picked = await picker.pickImage(
                source: ImageSource.gallery,
                imageQuality: 80,
              );
              if (picked != null) {
                setModalState(() => selectedImage = File(picked.path));
              }
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Header ──────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product == null ? 'Add Product' : 'Edit Product',
                          style: AppTextstyle.withColor(
                            AppTextstyle.withWeight(
                              AppTextstyle.h3,
                              FontWeight.bold,
                            ),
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

                    // ── Image picker ─────────────────────────────────
                    GestureDetector(
                      onTap: pickImage,
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[800] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? Colors.grey[700]!
                                : Colors.grey[300]!,
                          ),
                        ),
                        child: selectedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  selectedImage!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : (product?.imageurl.isNotEmpty == true &&
                                  product!.imageurl.startsWith('http'))
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: product.imageurl,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_outlined,
                                    size: 42,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tap to select image',
                                    style: AppTextstyle.withColor(
                                      AppTextstyle.bodysmall,
                                      Colors.grey[500]!,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    Center(
                      child: TextButton.icon(
                        onPressed: pickImage,
                        icon: const Icon(
                          Icons.photo_library_outlined,
                          size: 16,
                        ),
                        label: Text(
                          selectedImage != null
                              ? 'Change Image'
                              : 'Choose Image',
                        ),
                      ),
                    ),

                    // ── Product name ─────────────────────────────────
                    _field(
                      nameCtrl,
                      'Product Name *',
                      Icons.label_outline,
                      isDark: isDark,
                      validator: (v) =>
                          v?.trim().isEmpty == true ? 'Required' : null,
                    ),
                    const SizedBox(height: 14),

                    // ── Main Category ──────────────────────────────────
                    Obx(() {
                      final cats = cc.categories;
                      final manual = catManual.value;
                      final canChooseList = cats.isNotEmpty;

                      return _levelField(
                        isDark: isDark,
                        label: 'Category *',
                        manual: manual,
                        showToggle: canChooseList,
                        onToggle: () {
                          if (manual) {
                            catManual.value = false;
                          } else {
                            catManual.value = true;
                            selectedCat.value = null;
                            selectedSub.value = null;
                            selectedType.value = null;
                            subManual.value = true;
                            typeManual.value = true;
                          }
                        },
                        manualCtrl: catManualCtrl,
                        manualHint: 'e.g. Men, Women, Old Age',
                        dropdownHint: 'Select main category',
                        dropdownValue: selectedCat.value,
                        dropdownItems: cats
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(c.name),
                              ),
                            )
                            .toList(),
                        onDropdownChanged: (CategoryModel? v) {
                          selectedCat.value = v;
                          selectedSub.value = null;
                          selectedType.value = null;
                          final subs = v == null
                              ? <SubCategoryModel>[]
                              : cc.subsForParent(v.id);
                          subManual.value = subs.isEmpty;
                          typeManual.value = true;
                        },
                      );
                    }),
                    const SizedBox(height: 14),

                    // ── Subcategory ─────────────────────────────────────
                    Obx(() {
                      final cat = selectedCat.value;
                      final catIsManual = catManual.value;
                      final subs = (catIsManual || cat == null)
                          ? <SubCategoryModel>[]
                          : cc.subsForParent(cat.id);
                      final manual = catIsManual || subManual.value;
                      final canChooseList = !catIsManual && subs.isNotEmpty;

                      return _levelField(
                        isDark: isDark,
                        label: 'Subcategory *',
                        manual: manual,
                        showToggle: canChooseList,
                        enabled: catIsManual || cat != null,
                        onToggle: () {
                          if (subManual.value) {
                            subManual.value = false;
                          } else {
                            subManual.value = true;
                            selectedSub.value = null;
                            selectedType.value = null;
                            typeManual.value = true;
                          }
                        },
                        manualCtrl: subManualCtrl,
                        manualHint: 'e.g. Clothes, Shoes, Watches',
                        dropdownHint: catIsManual || cat == null
                            ? 'Select a category first'
                            : 'Select subcategory',
                        dropdownValue: selectedSub.value,
                        dropdownItems: subs
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.name),
                              ),
                            )
                            .toList(),
                        onDropdownChanged: (cat == null || catIsManual)
                            ? null
                            : (SubCategoryModel? v) {
                                selectedSub.value = v;
                                selectedType.value = null;
                                final types = v == null
                                    ? <TypeModel>[]
                                    : cc.typesForParent(v.id);
                                typeManual.value = types.isEmpty;
                              },
                      );
                    }),
                    const SizedBox(height: 14),

                    // ── Type (optional 3rd level) ───────────────────────
                    Obx(() {
                      final sub = selectedSub.value;
                      final subIsManual = catManual.value || subManual.value;
                      final types = (subIsManual || sub == null)
                          ? <TypeModel>[]
                          : cc.typesForParent(sub.id);
                      final manual = subIsManual || typeManual.value;
                      final canChooseList = !subIsManual && types.isNotEmpty;

                      return _levelField(
                        isDark: isDark,
                        label: 'Type (optional)',
                        manual: manual,
                        showToggle: canChooseList,
                        enabled: subIsManual || sub != null,
                        onToggle: () {
                          if (typeManual.value) {
                            typeManual.value = false;
                          } else {
                            typeManual.value = true;
                            selectedType.value = null;
                          }
                        },
                        manualCtrl: typeManualCtrl,
                        manualHint: 'e.g. Shirts, Pants, Nike (optional)',
                        dropdownHint: (subIsManual || sub == null)
                            ? 'Select a subcategory first'
                            : 'Select type',
                        dropdownValue: selectedType.value,
                        dropdownItems: types
                            .map(
                              (t) => DropdownMenuItem(
                                value: t,
                                child: Text(t.name),
                              ),
                            )
                            .toList(),
                        onDropdownChanged: (sub == null || subIsManual)
                            ? null
                            : (TypeModel? v) => selectedType.value = v,
                      );
                    }),
                    const SizedBox(height: 14),

                    // ── Price row ────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _field(
                            priceCtrl,
                            'Price (Rs) *',
                            Icons.attach_money,
                            isDark: isDark,
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              if (v?.trim().isEmpty == true) return 'Required';
                              if (double.tryParse(v!.trim()) == null)
                                return 'Invalid';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _field(
                            oldPriceCtrl,
                            'Old Price',
                            Icons.money_off,
                            isDark: isDark,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ── Stock ────────────────────────────────────────
                    _field(
                      stockCtrl,
                      'Stock Qty *',
                      Icons.inventory_outlined,
                      isDark: isDark,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v?.trim().isEmpty == true) return 'Required';
                        if (int.tryParse(v!.trim()) == null) return 'Invalid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    // ── Description ──────────────────────────────────
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 3,
                      validator: (v) =>
                          v?.trim().isEmpty == true ? 'Required' : null,
                      decoration: InputDecoration(
                        labelText: 'Description *',
                        alignLabelWithHint: true,
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(bottom: 48),
                          child: Icon(Icons.description_outlined),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark
                                ? Colors.grey[700]!
                                : Colors.grey[300]!,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Save button ──────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      child: Obx(
                        () => ElevatedButton(
                          onPressed: pc.isLoading.value
                              ? null
                              : () async {
                                  if (!(formKey.currentState?.validate() ??
                                      false))
                                    return;

                                  if (product == null &&
                                      selectedImage == null) {
                                    Get.snackbar(
                                      'Image Required',
                                      'Please select a product image',
                                      snackPosition: SnackPosition.BOTTOM,
                                    );
                                    return;
                                  }

                                  // ── Resolve / create Category ───────
                                  String catId, catName;
                                  if (catManual.value) {
                                    final name = catManualCtrl.text.trim();
                                    if (name.isEmpty) {
                                      Get.snackbar(
                                        'Category Required',
                                        'Please enter a category name',
                                        snackPosition: SnackPosition.BOTTOM,
                                      );
                                      return;
                                    }
                                    final id = await cc.addCategoryAndGetId(
                                      name,
                                      '🛍️',
                                    );
                                    if (id == null) return;
                                    catId = id;
                                    catName = name;
                                  } else {
                                    if (selectedCat.value == null) {
                                      Get.snackbar(
                                        'Category Required',
                                        'Please select a category',
                                        snackPosition: SnackPosition.BOTTOM,
                                      );
                                      return;
                                    }
                                    catId = selectedCat.value!.id;
                                    catName = selectedCat.value!.name;
                                  }

                                  // ── Resolve / create Subcategory ────
                                  final subIsManual =
                                      catManual.value || subManual.value;
                                  String subId, subName;
                                  if (subIsManual) {
                                    final name = subManualCtrl.text.trim();
                                    if (name.isEmpty) {
                                      Get.snackbar(
                                        'Subcategory Required',
                                        'Please enter a subcategory name',
                                        snackPosition: SnackPosition.BOTTOM,
                                      );
                                      return;
                                    }
                                    final id = await cc.addSubCategoryAndGetId(
                                      catId,
                                      name,
                                      '🏷️',
                                    );
                                    if (id == null) return;
                                    subId = id;
                                    subName = name;
                                  } else {
                                    if (selectedSub.value == null) {
                                      Get.snackbar(
                                        'Subcategory Required',
                                        'Please select a subcategory',
                                        snackPosition: SnackPosition.BOTTOM,
                                      );
                                      return;
                                    }
                                    subId = selectedSub.value!.id;
                                    subName = selectedSub.value!.name;
                                  }

                                  // ── Resolve / create Type (optional) ─
                                  final typeIsManual =
                                      subIsManual || typeManual.value;
                                  String typeId = '';
                                  String typeName = '';
                                  if (typeIsManual) {
                                    final name = typeManualCtrl.text.trim();
                                    if (name.isNotEmpty) {
                                      final id = await cc.addTypeAndGetId(
                                        subId,
                                        name,
                                        '🏷️',
                                      );
                                      if (id != null) {
                                        typeId = id;
                                        typeName = name;
                                      }
                                    }
                                  } else {
                                    typeId = selectedType.value?.id ?? '';
                                    typeName = selectedType.value?.name ?? '';
                                  }

                                  bool ok;
                                  if (product == null) {
                                    ok = await pc.addProduct(
                                      name: nameCtrl.text.trim(),
                                      category: catName,
                                      subCategory: subName,
                                      type: typeName,
                                      categoryId: catId,
                                      subCategoryId: subId,
                                      typeId: typeId,
                                      price: double.parse(
                                        priceCtrl.text.trim(),
                                      ),
                                      oldprice:
                                          oldPriceCtrl.text.trim().isNotEmpty
                                          ? double.tryParse(
                                              oldPriceCtrl.text.trim(),
                                            )
                                          : null,
                                      description: descCtrl.text.trim(),
                                      stock: int.parse(stockCtrl.text.trim()),
                                      sizes: ['S', 'M', 'L', 'XL'],
                                      imageFile: selectedImage,
                                    );
                                  } else {
                                    ok = await pc.updateProduct(
                                      id: product.id,
                                      data: {
                                        'name': nameCtrl.text.trim(),
                                        'category': catName,
                                        'subCategory': subName,
                                        'type': typeName,
                                        'categoryId': catId,
                                        'subCategoryId': subId,
                                        'typeId': typeId,
                                        'price': double.parse(
                                          priceCtrl.text.trim(),
                                        ),
                                        'description': descCtrl.text.trim(),
                                        'stock': int.parse(
                                          stockCtrl.text.trim(),
                                        ),
                                        'sizes': ['S', 'M', 'L', 'XL'],
                                        if (oldPriceCtrl.text.trim().isNotEmpty)
                                          'oldprice': double.tryParse(
                                            oldPriceCtrl.text.trim(),
                                          ),
                                      },
                                      newImageFile: selectedImage,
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
                          child: pc.isLoading.value
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Saving...',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                )
                              : Text(
                                  product == null
                                      ? 'Add Product'
                                      : 'Save Changes',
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
            );
          },
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    Product product,
    ProductController pc,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Product'),
        content: Text('Delete "${product.name}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              pc.deleteProduct(product.id);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ── Shared category/subcategory/type field: dropdown OR manual text ────────
  Widget _levelField<T>({
    required bool isDark,
    required String label,
    required bool manual,
    required bool showToggle,
    required VoidCallback onToggle,
    required TextEditingController manualCtrl,
    required String manualHint,
    required String dropdownHint,
    required T? dropdownValue,
    required List<DropdownMenuItem<T>> dropdownItems,
    required void Function(T?)? onDropdownChanged,
    bool enabled = true,
  }) {
    final primary = Get.theme.primaryColor;
    final labelColor = isDark ? Colors.grey[300]! : Colors.grey[700]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextstyle.withColor(
                AppTextstyle.withWeight(
                  AppTextstyle.bodysmall,
                  FontWeight.w600,
                ),
                labelColor,
              ),
            ),
            if (showToggle)
              GestureDetector(
                onTap: onToggle,
                child: Text(
                  manual ? 'Choose from list' : 'Type new',
                  style: AppTextstyle.withColor(
                    AppTextstyle.withWeight(
                      AppTextstyle.bodysmall,
                      FontWeight.w600,
                    ),
                    primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        manual
            ? TextFormField(
                controller: manualCtrl,
                validator: label.contains('*')
                    ? (v) => v?.trim().isEmpty == true ? 'Required' : null
                    : null,
                decoration: InputDecoration(
                  hintText: manualHint,
                  hintStyle: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primary),
                  ),
                ),
              )
            : Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<T>(
                    isExpanded: true,
                    value: dropdownValue,
                    hint: Text(
                      dropdownHint,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.grey[500] : Colors.grey[500],
                      ),
                    ),
                    items: dropdownItems,
                    onChanged: enabled ? onDropdownChanged : null,
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ),
              ),
      ],
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    required bool isDark,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 12,
          color: isDark ? Colors.grey[600] : Colors.grey[400],
        ),
        prefixIcon: Icon(icon),
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Get.theme.primaryColor),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }
}
