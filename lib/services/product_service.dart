import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class ProductService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Ambil semua produk beserta nama kategori
  Future<List<Product>> getProducts() async {
    try {
      final response = await supabase
          .from('products')
          .select('*, categories(name)')
          .order('name');

      return (response as List).map((item) {
        final map = item as Map<String, dynamic>;
        final category = map['categories'] as Map<String, dynamic>?;

        return Product(
          id: map['id'].toString(),
          name: map['name'] ?? '',
          price: (map['price'] as num?)?.toDouble() ?? 0.0,
          stock: (map['stock'] as int?) ?? 0,
          imageUrl: map['image_url'],
          description: map['description'] ?? '',
          categoryId: map['category_id']?.toString(),
          categoryName: category != null && category['name'] != null
              ? category['name'].toString()
              : null,
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  // Ambil produk berdasarkan ID
  Future<Product> getProductById(String id) async {
    try {
      final response = await supabase
          .from('products')
          .select('*, categories(name)')
          .eq('id', id)
          .single();

      final category = response['categories'] as Map<String, dynamic>?;

      return Product(
        id: response['id'].toString(),
        name: response['name'] ?? '',
        price: (response['price'] as num?)?.toDouble() ?? 0.0,
        stock: (response['stock'] as int?) ?? 0,
        imageUrl: response['image_url'],
        description: response['description'] ?? '',
        categoryId: response['category_id']?.toString(),
        categoryName: category != null && category['name'] != null
            ? category['name'].toString()
            : null,
      );
    } catch (e) {
      throw Exception('Failed to fetch product by ID: $e');
    }
  }
}