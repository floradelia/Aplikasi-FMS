import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order.dart';
import '../models/order_item.dart';

class OrderService {
  final supabase = Supabase.instance.client;

  Future<Order> createOrder(Order order, List<OrderItem> items) async {
    try {
      final response = await supabase
          .from('orders')
          .insert(order.toMap())
          .select()
          .single();

      final orderId = response['id'];
      if (orderId == null) {
        throw Exception('Gagal mendapatkan ID pesanan dari response Supabase');
      }

      final itemMaps = items.map((item) => item.toMap(orderId)).toList();
      await supabase.from('order_items').insert(itemMaps);

      return Order(
        id: orderId,
        userId: response['user_id'] ?? order.userId,
        name: response['name'] ?? order.name,
        phone: response['phone'] ?? order.phone,
        email: response['email'] ?? order.email,
        address: response['address'] ?? order.address,
        shippingMethod: response['shipping_method'] ?? order.shippingMethod,
        paymentMethod: response['payment_method'] ?? order.paymentMethod,
        total: (response['total'] as num?)?.toDouble() ?? order.total,
        shippingCost: (response['shipping_cost'] as num?)?.toDouble() ?? order.shippingCost,
        createdAt: response['created_at'] != null
            ? DateTime.tryParse(response['created_at'])
            : null,
        isMember: response['is_member'] ?? order.isMember,
        status: response['status'] ?? 'pending',
      );
    } catch (e) {
      print('Order creation failed: $e');
      rethrow;
    }
  }

  Future<List<Order>> getOrdersByUserId(String userId) async {
    try {
      final response = await supabase
          .from('orders')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final List<Order> orders = [];

      for (final orderMap in response) {
        final orderId = orderMap['id'];

        // Ambil order_items beserta relasi produk
        final itemsResponse = await supabase
            .from('order_items')
            .select('product_id, quantity, price, products(name, image_url)')
            .eq('order_id', orderId);

        final List<Map<String, dynamic>> itemMaps =
            (itemsResponse as List).cast<Map<String, dynamic>>();

        final order = await Order.fromSupabaseMap(orderMap, itemMaps);
        orders.add(order);
      }

      return orders;
    } catch (e) {
      print('Gagal mengambil pesanan user: $e');
      return [];
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await supabase
          .from('orders')
          .update({'status': newStatus})
          .eq('id', orderId);
    } catch (e) {
      print('Gagal memperbarui status pesanan: $e');
      rethrow;
    }
  }
}
