import 'package:get/get.dart';
import '../models/category_model.dart';
import '../service/category_service.dart';

class CategoryController extends GetxController {
  final CategoryService _service = CategoryService();

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<SubCategoryModel> subCategories = <SubCategoryModel>[].obs;
  final RxList<SubCategoryModel> allSubCategories = <SubCategoryModel>[].obs;
  final RxList<TypeModel> allTypes = <TypeModel>[].obs;

  final Rx<CategoryModel?> selectedCategory = Rx<CategoryModel?>(null);
  final Rx<SubCategoryModel?> selectedSubCategory = Rx<SubCategoryModel?>(null);

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // ✅ Seed defaults first, then start streams
    _initCategories();
  }

  Future<void> _initCategories() async {
    // Seed default categories if Firestore is empty
    // (also idempotently syncs any missing default subs/types)
    await _service.seedDefaultsIfEmpty();

    // Now stream live data
    _service.streamCategories().listen((cats) {
      categories.value = cats;
    });
    _service.streamAllSubCategories().listen((subs) {
      allSubCategories.value = subs;
    });
    _service.streamAllTypes().listen((types) {
      allTypes.value = types;
    });
  }

  // ── Select category → load its subcategories ─────────────────────────────
  void selectCategory(CategoryModel cat) {
    if (selectedCategory.value?.id == cat.id) return;
    selectedCategory.value = cat;
    selectedSubCategory.value = null;
    _service.streamSubCategories(cat.id).listen((subs) {
      subCategories.value = subs;
    });
  }

  void selectSubCategory(SubCategoryModel sub) {
    selectedSubCategory.value = selectedSubCategory.value?.id == sub.id
        ? null
        : sub;
  }

  void clearSelection() {
    selectedCategory.value = null;
    selectedSubCategory.value = null;
    subCategories.clear();
  }

  // ── Get subcategories for a given parentId ────────────────────────────────
  List<SubCategoryModel> subsForParent(String parentId) =>
      allSubCategories.where((s) => s.parentId == parentId).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  // ── Get types for a given subcategory id ──────────────────────────────────
  List<TypeModel> typesForParent(String subCategoryId) =>
      allTypes.where((t) => t.parentId == subCategoryId).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  // ── Category CRUD ─────────────────────────────────────────────────────────
  Future<bool> addCategory({required String name, required String icon}) async {
    isLoading.value = true;
    try {
      final order = categories.length;
      await _service.addCategory(
        CategoryModel(
          name: name,
          icon: icon,
          order: order,
          createdAt: DateTime.now(),
        ),
      );
      Get.snackbar(
        'Added',
        '"$name" category added',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e', snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateCategory(String id, String name, String icon) async {
    isLoading.value = true;
    try {
      await _service.updateCategory(id, {'name': name, 'icon': icon});
      Get.snackbar(
        'Updated',
        'Category updated',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e', snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _service.deleteCategory(id);
      if (selectedCategory.value?.id == id) clearSelection();
      Get.snackbar(
        'Deleted',
        'Category and its subcategories removed',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  // ── SubCategory CRUD ──────────────────────────────────────────────────────
  Future<bool> addSubCategory({
    required String parentId,
    required String name,
    required String icon,
  }) async {
    isLoading.value = true;
    try {
      final order = subsForParent(parentId).length;
      await _service.addSubCategory(
        SubCategoryModel(
          parentId: parentId,
          name: name,
          icon: icon,
          order: order,
          createdAt: DateTime.now(),
        ),
      );
      Get.snackbar(
        'Added',
        '"$name" subcategory added',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e', snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateSubCategory(String id, String name, String icon) async {
    isLoading.value = true;
    try {
      await _service.updateSubCategory(id, {'name': name, 'icon': icon});
      Get.snackbar(
        'Updated',
        'Subcategory updated',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e', snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteSubCategory(String id) async {
    try {
      await _service.deleteSubCategory(id);
      Get.snackbar(
        'Deleted',
        'Subcategory removed',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  // ── Type (3rd level) CRUD ─────────────────────────────────────────────────
  Future<bool> addType({
    required String parentId,
    required String name,
    required String icon,
  }) async {
    isLoading.value = true;
    try {
      final order = typesForParent(parentId).length;
      await _service.addType(
        TypeModel(
          parentId: parentId,
          name: name,
          icon: icon,
          order: order,
          createdAt: DateTime.now(),
        ),
      );
      Get.snackbar(
        'Added',
        '"$name" type added',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e', snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateType(String id, String name, String icon) async {
    isLoading.value = true;
    try {
      await _service.updateType(id, {'name': name, 'icon': icon});
      Get.snackbar(
        'Updated',
        'Type updated',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e', snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteType(String id) async {
    try {
      await _service.deleteType(id);
      Get.snackbar(
        'Deleted',
        'Type removed',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed: $e', snackPosition: SnackPosition.BOTTOM);
    }
  }

  // ── Create-and-get-id helpers (used by "type manually" fields) ─────────────
  // These create a brand new category/subcategory/type on the fly and
  // return its Firestore id, for forms where the dropdown is empty or the
  // admin wants to add a new option without leaving the product form.
  Future<String?> addCategoryAndGetId(String name, String icon) async {
    try {
      final order = categories.length;
      final id = await _service.addCategory(
        CategoryModel(
          name: name,
          icon: icon,
          order: order,
          createdAt: DateTime.now(),
        ),
      );
      return id;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create category: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }
  }

  Future<String?> addSubCategoryAndGetId(
    String parentId,
    String name,
    String icon,
  ) async {
    try {
      final order = subsForParent(parentId).length;
      final id = await _service.addSubCategory(
        SubCategoryModel(
          parentId: parentId,
          name: name,
          icon: icon,
          order: order,
          createdAt: DateTime.now(),
        ),
      );
      return id;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create subcategory: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }
  }

  Future<String?> addTypeAndGetId(
    String parentId,
    String name,
    String icon,
  ) async {
    try {
      final order = typesForParent(parentId).length;
      final id = await _service.addType(
        TypeModel(
          parentId: parentId,
          name: name,
          icon: icon,
          order: order,
          createdAt: DateTime.now(),
        ),
      );
      return id;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create type: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }
  }

  // ── Manual seed / sync (for admin categories screen button) ────────────────
  Future<void> seedDefaults() => _service.seedDefaultsIfEmpty();

  Future<void> syncDefaults() => _service.seedAdditionalDefaults();
}
