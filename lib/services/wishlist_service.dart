import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class WishlistService {
  final supabase = Supabase.instance.client;

  /// Tambahkan produk ke wishlist
  Future<void> addToWishlist(String userId, String productId) async {
    await supabase.from('wishlist_item').upsert({
      'user_id': userId,
      'product_id': productId,
    });
  }

  /// Cek apakah produk sudah ada di wishlist
  Future<bool> isInWishlist(String userId, String productId) async {
    final result = await supabase
        .from('wishlist_item')
        .select()
        .eq('user_id', userId)
        .eq('product_id', productId)
        .maybeSingle();
    return result != null;
  }

  /// Toggle wishlist: tambahkan jika belum ada, hapus jika sudah ada
  Future<bool> toggleWishlist(String userId, String productId) async {
    final exists = await isInWishlist(userId, productId);
    if (exists) {
      await removeFromWishlist(userId, productId);
      return false;
    } else {
      await addToWishlist(userId, productId);
      return true;
    }
  }

  /// Ambil daftar produk di wishlist user
  Future<List<Product>> getWishlist(String userId) async {
    final response = await supabase
    .from('wishlist_item')
    .select('product:wishlist_product_id_fkey(*)') // ⬅️ perhatikan alias dan kolom
    .eq('user_id', userId);

    return response.map((item) {
      final productMap = item['product'] as Map<String, dynamic>;
      return Product.fromJson(productMap);
    }).toList();
    }

  /// Hapus produk dari wishlist user
  Future<void> removeFromWishlist(String userId, String productId) async {
    await supabase
        .from('wishlist_item')
        .delete()
        .eq('user_id', userId)
        .eq('product_id', productId);
  }
}
