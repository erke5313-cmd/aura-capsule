class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final String brand;
  final String thumbnail;
  final List<String> images;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.brand,
    required this.thumbnail,
    required this.images,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'] as List<dynamic>?;
    final parsedImages = rawImages != null
        ? rawImages.map((item) => item.toString()).toList()
        : <String>[];
    final thumb =
        json['thumbnail'] as String? ??
        (parsedImages.isNotEmpty ? parsedImages.first : '');

    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? 'Untitled Piece',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'capsule',
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      brand: json['brand'] as String? ?? 'AURA Studio',
      thumbnail: thumb,
      images: parsedImages.isNotEmpty ? parsedImages : [thumb],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'rating': rating,
      'brand': brand,
      'thumbnail': thumbnail,
      'images': images,
    };
  }
}
