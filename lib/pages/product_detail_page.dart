import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/product.dart';
import '../services/supabase_auth_service.dart';
import '../services/cart_service.dart';
import '../services/wishlist_service.dart';
import 'login_page.dart';
import 'cart_page.dart';
import 'checkout_page.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  bool _isInWishlist = false;
  bool _isInCart = false;
  int _quantity = 1;
  bool _showFullDescription = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialStatus());
  }

  Future<void> _loadInitialStatus() async {
    final auth = context.read<SupabaseAuthService>();
    final userId = auth.userId;
    if (userId == null) return;
    final wishList = await WishlistService().getWishlist(userId);
    final cartItems = await CartService().getCartItems(userId);
    setState(() {
      _isInWishlist = wishList.any((p) => p.id == widget.product.id);
      _isInCart = cartItems.any((ci) => ci.productId == widget.product.id);
    });
  }

  void _requireLogin() {
    final auth = context.read<SupabaseAuthService>();
    if (!auth.isAuthenticated) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cf = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');
    final auth = context.read<SupabaseAuthService>();
    final userId = auth.userId;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name),
        actions: [
          IconButton(
            icon: Icon(
              _isInCart ? Icons.shopping_cart : Icons.shopping_cart_outlined,
            ),
            onPressed: () {
              if (!auth.isAuthenticated) {
                _requireLogin();
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CartPage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: widget.product.imageUrl != null
                      ? Image.network(widget.product.imageUrl!, fit: BoxFit.cover)
                      : Container(
                          color: Colors.grey[200],
                          child: const Center(child: Icon(Icons.image, size: 64)),
                        ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: Icon(
                      _isInWishlist ? Icons.favorite : Icons.favorite_border,
                      color: _isInWishlist ? Colors.red : Colors.white,
                    ),
                    onPressed: () async {
                      if (!auth.isAuthenticated) {
                        _requireLogin();
                        return;
                      }
                      if (userId == null) return;
                      if (_isInWishlist) {
                        await WishlistService().removeFromWishlist(userId, widget.product.id);
                      } else {
                        await WishlistService().addToWishlist(userId, widget.product.id);
                      }
                      setState(() => _isInWishlist = !_isInWishlist);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _isInWishlist ? 'Produk ditambahkan ke favorit' : 'Produk dihapus dari favorit',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cf.format(widget.product.price),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF8BA989),
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final fullText = widget.product.description;
                      final maxLines = _showFullDescription ? null : 3;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullText,
                            style: Theme.of(context).textTheme.bodyLarge,
                            maxLines: maxLines,
                            overflow: _showFullDescription
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                          ),
                          if (fullText.length > 100)
                            TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _showFullDescription = !_showFullDescription;
                                });
                              },
                              icon: Icon(
                                _showFullDescription
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                size: 18,
                              ),
                              label: Text(
                                  _showFullDescription ? 'Sembunyikan' : 'Selengkapnya'),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(50, 30),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Text('Jumlah:'),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          if (_quantity > 1) {
                            setState(() => _quantity--);
                          }
                        },
                      ),
                      Text('$_quantity'),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () {
                          setState(() => _quantity++);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!auth.isAuthenticated) {
                          _requireLogin();
                          return;
                        }
                        if (userId == null) return;

                        await CartService().addToCart(userId, widget.product.id, _quantity);
                        setState(() => _isInCart = true);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Produk ditambahkan ke keranjang')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8BA989),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Tambah ke Keranjang'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        if (!auth.isAuthenticated) {
                          _requireLogin();
                          return;
                        }
                        if (userId == null) return;

                        await CartService().addBuyNowItem(
                          userId,
                          widget.product.id,
                          _quantity,
                        );

                        final items = await CartService().getBuyNowItems(userId);

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CheckoutPage(
                              cartItems: items,
                              isBuyNow: true,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF8BA989),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Beli Sekarang'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
