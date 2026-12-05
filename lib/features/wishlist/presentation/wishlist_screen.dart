import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../cart/presentation/cart_cubit.dart';
import '../../products/domain/product.dart';
import 'wishlist_cubit.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My Wishlist')),
        body: BlocBuilder<WishlistCubit, List<Product>>(builder: (context, products) {
          if (products.isEmpty) return const Center(child: Text('No saved products yet'));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: products.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, index) {
              final product = products[index];
              return ListTile(
                onTap: () => context.push('/product/${product.id}'),
                leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: CachedNetworkImage(
                  imageUrl: product.thumbnail, width: 56, height: 56, fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => const Icon(Icons.image_not_supported))),
                title: Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                trailing: Wrap(spacing: 0, children: [
                  IconButton(tooltip: 'Add to cart', onPressed: () async {
                    await context.read<CartCubit>().add(product);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to cart')));
                    }
                  }, icon: const Icon(Icons.add_shopping_cart)),
                  IconButton(tooltip: 'Remove from wishlist',
                    onPressed: () => context.read<WishlistCubit>().toggle(product),
                    icon: const Icon(Icons.favorite, color: Colors.red)),
                ]),
              );
            },
          );
        }),
      );
}
