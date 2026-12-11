class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.brand,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.images,
    required this.tags,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: _readInt(json['id']),
      title: _readString(json['title'], fallback: 'Unnamed product'),
      description: _readString(json['description']),
      category: _readString(json['category'], fallback: 'General'),
      brand: _readString(json['brand']),
      price: _readDouble(json['price']),
      discountPercentage: _readDouble(json['discountPercentage']),
      rating: _readDouble(json['rating']),
      stock: _readInt(json['stock']),
      thumbnail: _readString(json['thumbnail']),
      images: _readStringList(json['images']),
      tags: _readStringList(json['tags']),
    );
  }

  final int id;
  final String title;
  final String description;
  final String category;
  final String brand;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String thumbnail;
  final List<String> images;
  final List<String> tags;

  bool get hasDiscount => discountPercentage > 0;

  double get finalPrice {
    if (!hasDiscount) {
      return price;
    }
    final double discounted = price * (1 - (discountPercentage / 100));
    return discounted < 0 ? 0 : discounted;
  }

  bool get isAvailable => stock > 0;

  List<String> get gallery {
    if (images.isEmpty) {
      return thumbnail.isEmpty ? const <String>[] : <String>[thumbnail];
    }
    return images;
  }

  String get displayBrand => brand.isEmpty ? 'Unknown' : brand;

  String get displayRating => rating.toStringAsFixed(1);

  @override
  String toString() => 'Product(id: $id, title: $title)';
}

int _readInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

double _readDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 0;
  }
  return 0;
}

String _readString(Object? value, {String fallback = ''}) {
  if (value == null) {
    return fallback;
  }
  final String text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

List<String> _readStringList(Object? value) {
  if (value is! List) {
    return const <String>[];
  }
  return value
      .map((Object? item) => item.toString().trim())
      .where((String item) => item.isNotEmpty)
      .toList(growable: false);
}
