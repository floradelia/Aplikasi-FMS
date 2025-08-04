import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/supabase_auth_service.dart';
import '../services/cart_service.dart';
import '../models/cart_item.dart';
import 'checkout_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> _items = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCartItems();
  }

  Future<void> _loadCartItems() async {
    final auth = context.read<SupabaseAuthService>();
    final userId = auth.userId;
    if (userId == null) {
      setState(() {
        _error = 'Pengguna belum login';
        _isLoading = false;
      });
      return;
    }

    try {
      final items = await CartService().getCartItems(userId);
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Gagal memuat keranjang: $e';
        _isLoading = false;
      });
    }
  }

  double _calculateTotal() {
    return _items.fold(
      0, (sum, item) => sum + (item.product.price ?? 0) * item.quantity);
  }

  Future<void> _removeItem(String productId) async {
    final auth = context.read<SupabaseAuthService>();
    final userId = auth.userId;
    if (userId == null) return;
    await CartService().removeFromCart(userId, productId);
    _loadCartItems();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Keranjang Saya')),
        body: Center(child: Text(_error!)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Saya')),
      body: _items.isEmpty
          ? const Center(child: Text('Keranjang Anda kosong'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      final product = item.product;
                      final itemPrice = product.price ?? 0;
                      return ListTile(
                        leading: product.imageUrl != null
                            ? Image.network(
                                product.imageUrl!,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                            : const Icon(Icons.image),
                        title: Text(product.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Jumlah: ${item.quantity}'),
                            Text('Harga: Rp ${itemPrice.toStringAsFixed(0)}'),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _removeItem(product.id),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Total: Rp ${_calculateTotal().toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    CheckoutPage(cartItems: _items),
                              ),
                            );
                          },
                          child: const Text('Bayar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
