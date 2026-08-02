import 'package:ecommerce_app/service/wishlist_service.dart';
import 'package:get/get.dart';
import '../models/product_model.dart';
import 'auth_controller.dart';

class WishlistController extends GetxController {
  final WishlistService _service = WishlistService();
  final AuthController _authController = Get.find<AuthController>();

  final RxList<Product> wishlistItems = <Product>[].obs;
  final RxSet<String> wishlistIds = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    ever(_authController.userModel, (_) {
      if (_authController.isLoggedIn) {
        _listenToWishlist();
      } else {
        wishlistItems.clear();
        wishlistIds.clear();
      }
    });
    if (_authController.isLoggedIn) {
      _listenToWishlist();
    }
  }

  void _listenToWishlist() {
    final uid = _authController.user!.uid;
    _service.streamWishlist(uid).listen((items) {
      wishlistItems.value = items;
      wishlistIds.value = items.map((p) => p.id).toSet();
    });
  }

  bool isFavorite(String productId) => wishlistIds.contains(productId);

  Future<void> toggleFavorite(Product product) async {
    if (!_authController.isLoggedIn) {
      Get.snackbar(
        'Login Required',
        'Please sign in to save items',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final uid = _authController.user!.uid;
    if (isFavorite(product.id)) {
      await _service.removeFromWishlist(uid, product.id);
      wishlistIds.remove(product.id);
      Get.snackbar(
        'Removed',
        '${product.name} removed from wishlist',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } else {
      await _service.addToWishlist(uid, product);
      wishlistIds.add(product.id);
      Get.snackbar(
        'Saved ♥',
        '${product.name} added to wishlist',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> clearAll() async {
    if (!_authController.isLoggedIn) return;
    await _service.clearWishlist(_authController.user!.uid);
  }
}
