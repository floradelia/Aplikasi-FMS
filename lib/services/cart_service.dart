import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cart_item.dart';

class CartService {
  final supabase = Supabase.instance.client;

  Future<List<CartItem>> getCartItems(String userId) async {
    try {
      final response = await supabase
          .from('cart')
          .select('*, products(*)') // Perbaikan syntax select
          .eq('user_id', userId)
          .or('is_buy_now.is.null,is_buy_now.eq.false');

      print('Response cart items: $response'); // Log isi cart

      final filtered = (response as List)
          .where((map) => map['products'] != null)
          .map((map) => CartItem.fromMap(map))
          .toList();

      return filtered;
    } catch (e) {
      print('Gagal mengambil cart: $e');
      rethrow;
    }
  }

  Future<void> addToCart(String userId, String productId, int quantity) async {
    try {
      await supabase.from('cart').upsert({
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity,
        'is_buy_now': false,
      });
    } catch (e) {
      print('Gagal menambahkan ke cart: $e');
      rethrow;
    }
  }

  Future<void> addBuyNowItem(
      String userId, String productId, int quantity) async {
    try {
      await supabase
          .from('cart')
          .delete()
          .eq('user_id', userId)
          .eq('is_buy_now', true);
      await supabase.from('cart').insert({
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity,
        'is_buy_now': true,
      });
    } catch (e) {
      print('Gagal menambahkan Buy Now: $e');
      rethrow;
    }
  }

  Future<List<CartItem>> getBuyNowItems(String userId) async {
    try {
      final response = await supabase
          .from('cart')
          .select('*, products(*)') // Perbaikan syntax select
          .eq('user_id', userId)
          .eq('is_buy_now', true);

      print('Response Buy Now items: $response'); // Log isi Buy Now

      final filtered = (response as List)
          .where((map) => map['products'] != null)
          .map((map) => CartItem.fromMap(map))
          .toList();

      return filtered;
    } catch (e) {
      print('Gagal mengambil Buy Now: $e');
      rethrow;
    }
  }

  Future<void> removeFromCart(String userId, String productId) async {
    try {
      await supabase
          .from('cart')
          .delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
    } catch (e) {
      print('Gagal menghapus dari cart: $e');
      rethrow;
    }
  }

  Future<void> clearCart(String userId) async {
    try {
      await supabase
          .from('cart')
          .delete()
          .eq('user_id', userId)
          .or('is_buy_now.is.null,is_buy_now.eq.false');
    } catch (e) {
      print('Gagal menghapus isi cart biasa: $e');
      rethrow;
    }
  }

  Future<void> clearBuyNow(String userId) async {
    try {
      await supabase
          .from('cart')
          .delete()
          .eq('user_id', userId)
          .eq('is_buy_now', true);
    } catch (e) {
      print('Gagal menghapus isi Buy Now: $e');
      rethrow;
    }
  }
}
