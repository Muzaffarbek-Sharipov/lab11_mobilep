import 'dart:io';

import 'package:api_catalog/bloc/search_bloc.dart';
import 'package:api_catalog/bloc/search_event.dart';
import 'package:api_catalog/bloc/search_state.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final fixture = File('test/fixtures/product.json').readAsStringSync();

  String page(String body) =>
      '{"products": [$body], "total": 1, "skip": 0, "limit": 30}';

  blocTest<SearchBloc, SearchState>(
    'phone gives loading then results',
    build: () => SearchBloc(ProductApi(
      client: MockClient((_) async => http.Response(page(fixture), 200)),
    )),
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    expect: () => [isA<SearchLoading>(), isA<SearchResults>()],
  );

  blocTest<SearchBloc, SearchState>(
    'a blank query gives only idle and sends no request',
    build: () => SearchBloc(ProductApi(
      client: MockClient((_) async => throw StateError('no request expected')),
    )),
    act: (bloc) => bloc.add(const SearchSubmitted(' ')),
    expect: () => [isA<SearchIdle>()],
  );

  blocTest<SearchBloc, SearchState>(
    'no matches gives the empty state, not an error',
    build: () => SearchBloc(ProductApi(
      client: MockClient((_) async =>
          http.Response('{"products": [], "total": 0, "skip": 0, "limit": 0}', 200)),
    )),
    act: (bloc) => bloc.add(const SearchSubmitted('zzzz')),
    expect: () => [isA<SearchLoading>(), isA<SearchEmpty>()],
  );

  blocTest<SearchBloc, SearchState>(
    'a new search cancels the old one: only laptop results appear',
    build: () => SearchBloc(ProductApi(
      client: MockClient((request) async {
        final q = request.url.queryParameters['q'];
        if (q == 'phone') {
          await Future<void>.delayed(const Duration(milliseconds: 300));
        }
        final title = q == 'phone' ? 'Phone' : 'Laptop';
        return http.Response(
          page(fixture.replaceFirst('Essence Mascara Lash Princess', title)),
          200,
        );
      }),
    )),
    act: (bloc) async {
      bloc.add(const SearchSubmitted('phone'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const SearchSubmitted('laptop'));
    },
    wait: const Duration(milliseconds: 500),
    expect: () => [isA<SearchLoading>(), isA<SearchResults>()],
    verify: (bloc) {
      final results = bloc.state as SearchResults;
      expect(results.products.single.title, 'Laptop');
    },
  );
}
