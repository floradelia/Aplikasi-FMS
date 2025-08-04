import 'product.dart';

class CartItem {
final String id;
final String userId;
final String productId;
final int quantity;
final Product product;

CartItem({
required this.id,
required this.userId,
required this.productId,
required this.quantity,
required this.product,
});

factory CartItem.fromMap(Map<String, dynamic> map) {
return CartItem(
id: map['id'].toString(),
userId: map['user_id'].toString(),
productId: map['product_id'].toString(),
quantity: map['quantity'] ?? 1,
product: map['products'] != null
? Product.fromJson(map['products'])
: Product.empty(), // fallback jika null
);
}

Map<String, dynamic> toMap() {
return {
'user_id': userId,
'product_id': productId,
'quantity': quantity,
};
}
}