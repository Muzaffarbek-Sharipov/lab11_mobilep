import 'dart:io';

import 'package:api_catalog/data/product_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final fixture = File('test/fixtures/product.json').readAsStringSync();

  test('getProducts returns the products inside a page', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/products');
      expect(request.url.queryParameters['limit'], '20');
      return http.Response(
        '{"products": [$fixture], "total": 194, "skip": 0, "limit": 20}',
        200,
      );
    });

    final page = await ProductApi(client: client).getProducts();

    expect(page.products, hasLength(1));
    expect(page.products.first.title, 'Essence Mascara Lash Princess');
    expect(page.total, 194);
  });

  test('getProduct throws ApiException on 404', () async {
    final client = MockClient(
      (_) async => http.Response('{"message":"Product with id \'0\' not found"}', 404),
    );

    expect(
      ProductApi(client: client).getProduct(0),
      throwsA(isA<ApiException>()),
    );
  });

  test('lost connection and bad JSON also end as ApiException', () async {
    final offline = MockClient((_) async => throw http.ClientException('no route'));
    final garbage = MockClient((_) async => http.Response('<html>', 200));

    await expectLater(ProductApi(client: offline).search('x'), throwsA(isA<ApiException>()));
    await expectLater(ProductApi(client: garbage).getProduct(1), throwsA(isA<ApiException>()));
  });
}
