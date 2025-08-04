import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/wishlist_service.dart';
import '../services/supabase_auth_service.dart';
import '../models/product.dart';
import 'product_detail_page.dart';
import 'login_page.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  List<Product> _wishlist = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWishlist();
    });
  }

  Future<void> _loadWishlist() async {
    final auth = context.read<SupabaseAuthService>();
    final userId = auth.userId;
    if (userId == null) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      return;
    }

    try {
      final items = await WishlistService().getWishlist(userId);
      setState(() {
        _wishlist = items;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat wishlist: $e')),
      );
    }
  }

  Future<void> _removeFromWishlist(String productId) async {
    final auth = context.read<SupabaseAuthService>();
    final userId = auth.userId;
    if (userId == null) return;
    await WishlistService().removeFromWishlist(userId, productId);
    _loadWishlist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist Saya')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _wishlist.isEmpty
              ? const Center(child: Text('Wishlist Anda kosong'))
              : ListView.builder(
                  itemCount: _wishlist.length,
                  itemBuilder: (context, index) {
                    final product = _wishlist[index];
                    return ListTile(
                      leading: product.imageUrl != null
                          ? Image.network(product.imageUrl!,
                              width: 50, height: 50, fit: BoxFit.cover)
                          : const Icon(Icons.image),
                      title: Text(product.name),
                      subtitle: Text('Rp ${product.price.toStringAsFixed(0)}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await _removeFromWishlist(product.id);
                        },
                      ),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailPage(product: product),
                          ),
                        );
                        _loadWishlist(); // Refresh saat kembali
                      },
                    );
                  },
                ),
    );
  }
}
