import 'dart:convert';
import 'dart:io';

import 'package:api_catalog/models/product.dart';
import 'package:api_catalog/models/product_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Product parses the saved fixture', () {
    final json = jsonDecode(File('test/fixtures/product.json').readAsStringSync())
        as Map<String, dynamic>;
    final product = Product.fromJson(json);

    expect(product.title, 'Essence Mascara Lash Princess');
    expect(product.price, isA<double>());
    expect(product.price, 9.99);
    expect(product.tags, ['beauty', 'mascara']);
    expect(product.reviews, hasLength(3));
    expect(product.reviews.first.date.year, 2025);
    expect(product.dimensions.width, 15.14);
  });

  test('missing brand is null and missing tags become an empty list', () {
    final product = Product.fromJson({
      'id': 2,
      'title': 'Bare product',
      'description': 'No extras',
      'price': 10, // an int on the wire, not a double
      'rating': 4,
      'thumbnail': 'https://example.com/t.png',
      'dimensions': {'width': 1, 'height': 2, 'depth': 3},
    });

    expect(product.brand, isNull);
    expect(product.tags, isEmpty);
    expect(product.price, 10.0);
    expect(product.reviews, isEmpty);
  });

  test('ProductPage reuses Product.fromJson', () {
    final item = jsonDecode(File('test/fixtures/product.json').readAsStringSync());
    final page = ProductPage.fromJson({
      'products': [item],
      'total': 194,
      'skip': 0,
      'limit': 30,
    });

    expect(page.products, hasLength(1));
    expect(page.total, 194);
    expect(page.limit, 30);
  });
}
