import 'review.dart';

class Dimensions {
  const Dimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  final double width;
  final double height;
  final double depth;

  factory Dimensions.fromJson(Map<String, dynamic> json) => Dimensions(
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        depth: (json['depth'] as num).toDouble(),
      );
}

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.rating,
    required this.tags,
    required this.thumbnail,
    required this.images,
    required this.dimensions,
    required this.reviews,
    this.brand,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final double rating;
  final String? brand;
  final List<String> tags;
  final String thumbnail;
  final List<String> images;
  final Dimensions dimensions;
  final List<Review> reviews;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as int,
        title: json['title'] as String,
        description: json['description'] as String,
        price: (json['price'] as num).toDouble(),
        rating: (json['rating'] as num).toDouble(),
        // some products have no brand at all
        brand: json['brand'] as String?,
        // a missing or null tags key becomes an empty list
        tags: (json['tags'] as List?)?.cast<String>() ?? const [],
        thumbnail: json['thumbnail'] as String,
        images: (json['images'] as List?)?.cast<String>() ?? const [],
        dimensions:
            Dimensions.fromJson(json['dimensions'] as Map<String, dynamic>),
        reviews: ((json['reviews'] as List?) ?? const [])
            .map((e) => Review.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
