import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order.dart';
import '../services/order_service.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> with TickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  final currencyFormat = NumberFormat.currency(symbol: 'Rp ', decimalDigits: 0);
  late Future<List<Order>> _ordersFuture;
  final Map<String, String> _statusLabels = {
    'pending': 'Menunggu',
    'processing': 'Diproses',
    'shipped': 'Dikirim',
    'delivered': 'Selesai',
    'cancelled': 'Dibatalkan',
  };

  final List<String> _statusKeys = ['pending', 'processing', 'shipped', 'delivered', 'cancelled'];
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _ordersFuture = _fetchUserOrders();
    _tabController = TabController(length: _statusKeys.length, vsync: this);
  }

  Future<List<Order>> _fetchUserOrders() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];
    return await OrderService().getOrdersByUserId(user.id);
  }

  Future<void> _markAsReceived(String orderId) async {
    await OrderService().updateOrderStatus(orderId, 'delivered');
    setState(() {
      _ordersFuture = _fetchUserOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _statusKeys.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pesanan Saya'),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: _statusKeys.map((status) => Tab(text: _statusLabels[status])).toList(),
          ),
        ),
        body: FutureBuilder<List<Order>>(
          future: _ordersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Belum ada pesanan.'));
            }
            final orders = snapshot.data!;
            return TabBarView(
              controller: _tabController,
              children: _statusKeys.map((statusKey) {
                final filtered = orders.where((o) => o.status == statusKey).toList();
                if (filtered.isEmpty) {
                  return const Center(child: Text('Belum ada pesanan.'));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (context, index) {
                    final order = filtered[index];
                    final subtotal = order.items.fold<double>(
                      0,
                      (sum, item) => sum + (item.price ?? 0) * item.quantity,
                    );
                    final discount = order.isMember ? subtotal * 0.1 : 0;
                    final shipping = order.shippingCost ?? 0;
                    final total = subtotal - discount + shipping;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Order #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('Status: ${_statusLabels[order.status] ?? order.status}'),
                            const Divider(height: 16),
                            ...order.items.map((item) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    margin: const EdgeInsets.only(right: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.grey[200],
                                      image: item.product?.imageUrl != null
                                      ? DecorationImage(
                                        image: NetworkImage(item.product!.imageUrl!),
                                        fit: BoxFit.cover,
                                      )
                                      : null,
                                    ),
                                    child: item.product?.imageUrl == null
                                    ? const Icon(Icons.image_not_supported)
                                    : null,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.product?.name ?? 'Produk tidak ditemukan',
                                        style: const TextStyle(fontWeight: FontWeight.w500)),
                                        const SizedBox(height: 4),
                                        Text('Jumlah: ${item.quantity}'),
                                        Text('Harga: ${currencyFormat.format(item.price)}'),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                            const SizedBox(height: 12),
                            _buildPriceRow('Subtotal', subtotal),
                            if (order.isMember) _buildPriceRow('Diskon Member (10%)', -discount.toDouble()),
                            _buildPriceRow('Ongkos Kirim', shipping),
                            const Divider(),
                            _buildPriceRow('Total', total, bold: true),
                            if (order.status == 'shipped')
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _markAsReceived(order.id),
                                child: const Text('Pesanan Diterima'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            currencyFormat.format(value),
            style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}