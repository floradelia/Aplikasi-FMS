import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

class PaymentReceiptPage extends StatelessWidget {
  final Order order;
  final List<CartItem> cartItems;

  const PaymentReceiptPage({
    super.key,
    required this.order,
    required this.cartItems,
  });

  double get subtotal {
    return cartItems.fold(
      0,
      (sum, item) => sum + (item.product.price ?? 0) * item.quantity,
    );
  }

  double get discount {
    return order.isMember ? subtotal * 0.1 : 0;
  }

  double get shippingCost {
    return order.shippingCost ?? 0;
  }

  double get total {
    return subtotal + shippingCost - discount;
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = order.createdAt != null
        ? DateFormat('dd MMM yyyy, HH:mm').format(order.createdAt!.toLocal())
        : DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bukti Pembayaran'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('Informasi Produk', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...cartItems.map((item) {
              final product = item.product;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(product.name),
                subtitle: Text('Jumlah: ${item.quantity}'),
                trailing: Text('Rp ${(product.price ?? 0).toStringAsFixed(0)}'),
              );
            }).toList(),
            const Divider(),
            ListTile(
              title: const Text('Subtotal'),
              trailing: Text('Rp ${subtotal.toStringAsFixed(0)}'),
            ),
            ListTile(
              title: const Text('Ongkos Kirim'),
              trailing: Text('Rp ${shippingCost.toStringAsFixed(0)}'),
            ),
            if (order.isMember)
              ListTile(
                title: const Text('Diskon Member (10%)'),
                trailing: Text('- Rp ${discount.toStringAsFixed(0)}'),
              ),
            ListTile(
              title: const Text('Total Bayar'),
              trailing: Text('Rp ${total.toStringAsFixed(0)}'),
            ),
            const Divider(),
            const SizedBox(height: 8),
            const Text('Informasi Pembeli', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Nama: ${order.name}'),
            Text('Email: ${order.email}'),
            Text('Telepon: ${order.phone}'),
            const SizedBox(height: 8),
            Text('Alamat: ${order.address}'),
            const SizedBox(height: 8),
            Text('Metode Pengiriman: ${order.shippingMethod}'),
            Text('Metode Pembayaran: ${order.paymentMethod}'),
            const SizedBox(height: 8),
            Text('Waktu Pesan: $formattedDate'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Selesai'),
            ),
          ],
        ),
      ),
    );
  }
}
