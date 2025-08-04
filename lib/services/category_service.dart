import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category.dart';

class CategoryService {
  final SupabaseClient supabase = Supabase.instance.client;

  /// Mengambil semua kategori dari tabel 'categories'
  Future<List<Category>> getCategories() async {
    try {
      final response = await supabase.from('categories').select().order('name');

      return (response as List)
          .map((item) => Category.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }
}
