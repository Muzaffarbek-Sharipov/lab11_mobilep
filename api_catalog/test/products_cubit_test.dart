import 'dart:io';

import 'package:api_catalog/cubit/products_cubit.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final fixture = File('test/fixtures/product.json').readAsStringSync();

  blocTest<ProductsCubit, ProductsState>(
    'load emits loading then loaded',
    build: () => ProductsCubit(ProductApi(
      client: MockClient((_) async => http.Response(
            '{"products": [$fixture], "total": 194, "skip": 0, "limit": 20}',
            200,
          )),
    )),
    act: (cubit) => cubit.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsLoaded>()],
  );

  blocTest<ProductsCubit, ProductsState>(
    'load emits loading then error when the server fails',
    build: () => ProductsCubit(ProductApi(
      client: MockClient((_) async => http.Response('oops', 500)),
    )),
    act: (cubit) => cubit.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsError>()],
  );

  blocTest<ProductsCubit, ProductsState>(
    'a second loadMore while one is running sends no second request',
    build: () {
      return ProductsCubit(ProductApi(
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return http.Response(
            '{"products": [$fixture], "total": 3, "skip": 0, "limit": 1}',
            200,
          );
        }),
      ));
    },
    act: (cubit) async {
      await cubit.load();
      cubit.loadMore();
      await cubit.loadMore();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    verify: (cubit) {
      final state = cubit.state as ProductsLoaded;
      expect(state.products, hasLength(2));
    },
  );
}
