import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/details_cubit.dart';
import '../data/product_api.dart';
import '../models/product.dart';
import '../models/review.dart';
import '../widgets/error_view.dart';

void openDetails(BuildContext context, int id) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (c) => DetailsCubit(c.read<ProductApi>())..load(id),
        child: DetailsScreen(id: id),
      ),
    ),
  );
}

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: BlocBuilder<DetailsCubit, DetailsState>(
        builder: (context, state) => switch (state) {
          DetailsLoading() => const Center(child: CircularProgressIndicator()),
          DetailsError(:final message) => ErrorView(
              message,
              onRetry: () => context.read<DetailsCubit>().load(id),
            ),
          DetailsLoaded(:final product) => _DetailsBody(product),
        },
      ),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final d = product.dimensions;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: product.images.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => Image.network(
              product.images[i],
              errorBuilder: (_, _, _) => const SizedBox(
                width: 220,
                child: Icon(Icons.broken_image_outlined, size: 48),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(product.title, style: text.headlineSmall),
        const SizedBox(height: 4),
        Text('\$${product.price.toStringAsFixed(2)} · ★ ${product.rating.toStringAsFixed(1)}'),
        if (product.brand != null) Text('Brand: ${product.brand}'),
        const SizedBox(height: 12),
        Text(product.description),
        const SizedBox(height: 12),
        Text('Dimensions: ${d.width} × ${d.height} × ${d.depth}'),
        const Divider(height: 32),
        Text('Reviews (${product.reviews.length})', style: text.titleMedium),
        if (product.reviews.isEmpty) const Text('No reviews yet.'),
        for (final review in product.reviews) _ReviewTile(review),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile(this.review);

  final Review review;

  String get _date {
    final d = review.date;
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                Icon(
                  i <= review.rating ? Icons.star : Icons.star_border,
                  size: 18,
                  color: Colors.amber,
                ),
              const SizedBox(width: 8),
              Text(_date),
            ],
          ),
          Text(review.reviewerName, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(review.comment),
        ],
      ),
    );
  }
}
