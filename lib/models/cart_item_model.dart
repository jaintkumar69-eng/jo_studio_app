import 'package:get/get.dart';
import 'product_model.dart';

class CartItem {
  final Product product;
  // ✅ RxInt so quantity updates reactively without needing Obx wrappers
  final RxInt _quantity;
  String selectedSize;

  CartItem({required this.product, int quantity = 1, this.selectedSize = 'M'})
    : _quantity = quantity.obs;

  int get quantity => _quantity.value;
  set quantity(int val) => _quantity.value = val;

  // expose the rx for listening in widgets
  RxInt get rxQuantity => _quantity;

  double get totalPrice => product.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'productName': product.name,
      'productImage': product.imageurl,
      'productPrice': product.price,
      'quantity': quantity,
      'selectedSize': selectedSize,
      'totalPrice': totalPrice,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: Product(
        id: map['productId'] ?? '',
        name: map['productName'] ?? '',
        category: '',
        price: (map['productPrice'] ?? 0).toDouble(),
        imageurl: map['productImage'] ?? '',
        description: '',
      ),
      quantity: map['quantity'] ?? 1,
      selectedSize: map['selectedSize'] ?? 'M',
    );
  }
}
