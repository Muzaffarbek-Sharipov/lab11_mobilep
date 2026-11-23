import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/search_bloc.dart';
import '../bloc/search_event.dart';
import '../bloc/search_state.dart';
import '../data/product_api.dart';
import '../widgets/error_view.dart';
import '../widgets/product_tile.dart';
import 'details_screen.dart';

void openSearch(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (c) => SearchBloc(c.read<ProductApi>()),
        child: const SearchScreen(),
      ),
    ),
  );
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String query) =>
      context.read<SearchBloc>().add(SearchSubmitted(query));

  void _clear() {
    _controller.clear();
    context.read<SearchBloc>().add(const SearchCleared());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search products',
            border: InputBorder.none,
          ),
          onSubmitted: _submit,
        ),
        actions: [
          IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.clear),
            onPressed: _clear,
          ),
        ],
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) => switch (state) {
          SearchIdle() => const _Message(
              icon: Icons.search,
              text: 'Type a word and press search.',
            ),
          SearchLoading() => const Center(child: CircularProgressIndicator()),
          SearchEmpty(:final query) => _Message(
              icon: Icons.search_off,
              text: 'Nothing found for "$query".',
            ),
          SearchError(:final message) => ErrorView(
              message,
              onRetry: () => _submit(_controller.text),
            ),
          SearchResults(:final products) => ListView.builder(
              itemCount: products.length,
              itemBuilder: (_, i) => ProductTile(
                products[i],
                onTap: () => openDetails(context, products[i].id),
              ),
            ),
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: 12),
          Text(text),
        ],
      ),
    );
  }
}
