import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import '../widgets/error_view.dart';
import '../widgets/product_tile.dart';
import 'details_screen.dart';
import 'search_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => openSearch(context),
          ),
        ],
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) => switch (state) {
          ProductsLoading() => const Center(child: CircularProgressIndicator()),
          ProductsError(:final message) => ErrorView(
              message,
              onRetry: () => context.read<ProductsCubit>().load(),
            ),
          ProductsLoaded() => RefreshIndicator(
              onRefresh: () => context.read<ProductsCubit>().refresh(),
              child: _ProductList(state),
            ),
        },
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList(this.state);

  final ProductsLoaded state;

  @override
  Widget build(BuildContext context) {
    final products = state.products;
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: products.length + (state.hasMore ? 1 : 0),
      itemBuilder: (context, i) {
        if (i < products.length) {
          return ProductTile(
            products[i],
            onTap: () => openDetails(context, products[i].id),
          );
        }
        return _LoadMoreFooter(state);
      },
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter(this.state);

  final ProductsLoaded state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (state.loadMoreError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(state.loadMoreError!),
            ),
          if (state.isLoadingMore)
            const CircularProgressIndicator()
          else
            TextButton(
              onPressed: () => context.read<ProductsCubit>().loadMore(),
              child: Text('Load more (${state.products.length} of ${state.total})'),
            ),
        ],
      ),
    );
  }
}
