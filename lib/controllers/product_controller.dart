import 'dart:io';
import 'package:ecommerce_app/service/cloudinary_service.dart';
import 'package:ecommerce_app/service/product_service.dart';
import 'package:get/get.dart';
import '../models/product_model.dart';

class ProductController extends GetxController {
  final ProductService _service = ProductService();

  final RxList<Product> allProducts = <Product>[].obs;
  final RxList<Product> filteredProducts = <Product>[].obs;
  final RxList<String> categories = <String>['All'].obs;

  // Main category (e.g. "Men", "Women", "Children", "Teenagers", or "All")
  final RxString selectedCategory = 'All'.obs;

  // Sub category (e.g. "Shoes", "Clothes"). Empty string = no sub filter.
  final RxString selectedSubCategory = ''.obs;

  // Type (e.g. "Nike", "Shalwar Kameez"). Empty string = no type filter.
  final RxString selectedType = ''.obs;

  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToProducts();
    _loadCategories();
  }

  void _listenToProducts() {
    _service.streamProducts().listen((products) {
      allProducts.value = products;
      _applyFilter();
    });
  }

  Future<void> _loadCategories() async {
    final cats = await _service.getCategories();
    categories.value = cats;
  }

  // ── Set main category ──────────────────────────────────────────────────
  // Selecting a new main category always clears subcategory + type.
  void setCategory(String category) {
    selectedCategory.value = category;
    selectedSubCategory.value = '';
    selectedType.value = '';
    _applyFilter();
  }

  // ── Set subcategory (requires a main category to already be selected) ───
  // Selecting a new subcategory always clears the type filter.
  void setSubCategory(String subCategory) {
    selectedSubCategory.value = subCategory;
    selectedType.value = '';
    _applyFilter();
  }

  // ── Set type (3rd level, requires main category + subcategory) ──────────
  void setType(String type) {
    selectedType.value = type;
    _applyFilter();
  }

  // ── Clear only the subcategory (and type), keep main category ───────────
  void clearSubCategory() {
    selectedSubCategory.value = '';
    selectedType.value = '';
    _applyFilter();
  }

  // ── Clear only the type, keep main category + subcategory ───────────────
  void clearType() {
    selectedType.value = '';
    _applyFilter();
  }

  void setSearch(String query) {
    searchQuery.value = query;
    _applyFilter();
  }

  void _applyFilter() {
    var list = List<Product>.from(allProducts);

    final mainCat = selectedCategory.value;
    final subCat = selectedSubCategory.value;
    final type = selectedType.value;

    if (mainCat != 'All') {
      final mq = mainCat.toLowerCase();
      list = list.where((p) => p.category.toLowerCase() == mq).toList();

      if (subCat.isNotEmpty) {
        final sq = subCat.toLowerCase();
        list = list.where((p) => p.subCategory.toLowerCase() == sq).toList();

        if (type.isNotEmpty) {
          final tq = type.toLowerCase();
          list = list.where((p) => p.type.toLowerCase() == tq).toList();
        }
      }
    }

    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      list = list
          .where(
            (p) =>
                p.name.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q) ||
                p.subCategory.toLowerCase().contains(q) ||
                p.type.toLowerCase().contains(q),
          )
          .toList();
    }

    filteredProducts.value = list;
  }

  // ── ADD ───────────────────────────────────────────────────────────────────
  Future<bool> addProduct({
    required String name,
    required String category,
    String subCategory = '',
    String type = '',
    String categoryId = '',
    String subCategoryId = '',
    String typeId = '',
    required double price,
    double? oldprice,
    required String description,
    required int stock,
    required List<String> sizes,
    File? imageFile,
    String existingImageUrl = '',
  }) async {
    isLoading.value = true;
    try {
      String imageUrl = existingImageUrl;
      if (imageFile != null) {
        Get.snackbar(
          'Uploading',
          'Uploading product image...',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );

        final uploaded = await CloudinaryService.uploadImage(
          imageFile,
          folder: 'ecommerce_products',
        );

        if (uploaded == null || uploaded.isEmpty) {
          Get.snackbar(
            'Upload Failed',
            'Could not upload image. Check your Cloudinary preset.',
            snackPosition: SnackPosition.BOTTOM,
          );
          isLoading.value = false;
          return false;
        }
        imageUrl = uploaded;
      }

      if (imageUrl.isEmpty) {
        Get.snackbar(
          'Image Required',
          'Please select a product image.',
          snackPosition: SnackPosition.BOTTOM,
        );
        isLoading.value = false;
        return false;
      }

      final product = Product(
        name: name,
        category: category,
        subCategory: subCategory,
        type: type,
        categoryId: categoryId,
        subCategoryId: subCategoryId,
        typeId: typeId,
        price: price,
        oldprice: oldprice,
        imageurl: imageUrl,
        description: description,
        stock: stock,
        sizes: sizes,
        createdAt: DateTime.now(),
      );

      await _service.addProduct(product);
      await _loadCategories();

      Get.snackbar(
        'Success ✓',
        '"$name" added successfully',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add product: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── UPDATE ────────────────────────────────────────────────────────────────
  Future<bool> updateProduct({
    required String id,
    required Map<String, dynamic> data,
    File? newImageFile,
  }) async {
    isLoading.value = true;
    try {
      if (newImageFile != null) {
        Get.snackbar(
          'Uploading',
          'Uploading new image...',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );

        final uploaded = await CloudinaryService.uploadImage(
          newImageFile,
          folder: 'ecommerce_products',
        );

        if (uploaded == null || uploaded.isEmpty) {
          Get.snackbar(
            'Upload Failed',
            'Could not upload image.',
            snackPosition: SnackPosition.BOTTOM,
          );
          isLoading.value = false;
          return false;
        }
        data['imageurl'] = uploaded;
      }

      await _service.updateProduct(id, data);
      await _loadCategories();

      Get.snackbar(
        'Updated ✓',
        'Product updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update product: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ── DELETE ────────────────────────────────────────────────────────────────
  Future<void> deleteProduct(String id) async {
    try {
      await _service.deleteProduct(id);
      Get.snackbar(
        'Deleted',
        'Product removed',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
