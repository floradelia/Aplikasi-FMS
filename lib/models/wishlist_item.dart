class WishlistItem {
  final String id;
  final String userId;
  final String productId;

  WishlistItem({
    required this.id,
    required this.userId,
    required this.productId,
  });

  factory WishlistItem.fromMap(Map<String, dynamic> map) {
    return WishlistItem(
      id: map['id'].toString(),
      userId: map['user_id'],
      productId: map['product_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'product_id': productId,
    };
  }
}
