import 'product.dart';

class OrderItem {
  final String productId;
  final Product? product;
  final int quantity;
  final double price;

  OrderItem({
    required this.productId,
    this.product,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toMap(String orderId) {
    return {
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'price': price,
    };
  }
}