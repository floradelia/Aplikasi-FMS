import '../models/order_item.dart';
import '../services/product_service.dart';

class Order {
  final String id;
  final String userId;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String shippingMethod;
  final String paymentMethod;
  final double total;
  final double shippingCost;
  final bool isMember;
  final String status;
  final DateTime? createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.shippingMethod,
    required this.paymentMethod,
    required this.total,
    required this.shippingCost,
    this.isMember = false,
    this.status = 'pending',
    this.createdAt,
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'shipping_method': shippingMethod,
      'payment_method': paymentMethod,
      'total': total,
      'shipping_cost': shippingCost,
      'is_member': isMember,
      'status': status,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] ?? '',
      userId: map['user_id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      shippingMethod: map['shipping_method'] ?? '',
      paymentMethod: map['payment_method'] ?? '',
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      shippingCost: (map['shipping_cost'] as num?)?.toDouble() ?? 0.0,
      isMember: map['is_member'] == true || map['is_member'] == 1,
      status: map['status'] ?? 'pending',
      createdAt: map['created_at'] is String
          ? DateTime.tryParse(map['created_at'])
          : (map['created_at'] is DateTime ? map['created_at'] : null),
    );
  }

  static Future<Order> fromSupabaseMap(
    Map<String, dynamic> map,
    List<Map<String, dynamic>> itemMaps,
  ) async {
    final productService = ProductService();
    final items = await Future.wait(
      itemMaps.map((itemMap) async {
        final productId = itemMap['product_id'] ?? '';
        final product = await productService.getProductById(productId);
        return OrderItem(
          productId: productId,
          product: product,
          quantity: itemMap['quantity'] ?? 0,
          price: (itemMap['price'] as num?)?.toDouble() ?? 0.0,
        );
      }),
    );

    final order = Order.fromMap(map);
    return Order(
      id: order.id,
      userId: order.userId,
      name: order.name,
      phone: order.phone,
      email: order.email,
      address: order.address,
      shippingMethod: order.shippingMethod,
      paymentMethod: order.paymentMethod,
      total: order.total,
      shippingCost: order.shippingCost,
      isMember: order.isMember,
      status: order.status,
      createdAt: order.createdAt,
      items: items,
    );
  }
}
