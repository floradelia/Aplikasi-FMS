class Product {
  final String id;
  final String name;
  final double price;
  final int stock;
  final String? imageUrl;
  final String description;
  final String? categoryId;
  final String? categoryName;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.imageUrl,
    this.description = '',
    this.categoryId,
    this.categoryName,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final category = json['categories'] as Map<String, dynamic>?;
    return Product(
      id: json['id'].toString(),
      name: json['name'] ?? 'Unnamed',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] ?? 0,
      imageUrl: json['image_url'],
      description: json['description'] ?? '',
      categoryId: json['category_id']?.toString(),
      categoryName: category?['name']?.toString(),
    );
  }

  factory Product.empty() {
    return Product(
      id: '',
      name: 'Produk tidak ditemukan',
      price: 0.0,
      stock: 0,
      imageUrl: null,
      description: '',
      categoryId: null,
      categoryName: null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'stock': stock,
      'image_url': imageUrl,
      'description': description,
      'category_id': categoryId,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    double? price,
    int? stock,
    String? imageUrl,
    String? description,
    String? categoryId,
    String? categoryName,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
    );
  }
}