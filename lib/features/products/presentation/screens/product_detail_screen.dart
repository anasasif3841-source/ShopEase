
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../injection/injection_container.dart';
import '../../../cart/presentation/cart_cubit.dart';
import '../../../wishlist/presentation/wishlist_cubit.dart';
import '../../domain/product.dart';
import '../../domain/products_repository.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
  });

  final int productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product> _productFuture;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  @override
  void didUpdateWidget(covariant ProductDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.productId != widget.productId) {
      _currentImageIndex = 0;
      _loadProduct();
    }
  }

  void _loadProduct() {
    _productFuture =
        getIt<ProductsRepository>().getProduct(widget.productId);
  }

  Future<void> _shareProduct(Product product) async {
    final String productUrl;

    if (kIsWeb) {
      productUrl =
          Uri.base.resolve('/product/${product.id}').toString();
    } else {
      productUrl = Uri(
        scheme: 'shopease',
        host: 'app',
        path: '/product/${product.id}',
      ).toString();
    }

    final message = '''
Check out ${product.title} on ShopEase!

Price: \$${product.price.toStringAsFixed(2)}

${product.description}

View Product:
$productUrl
''';

    await Share.share(message);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product>(
      future: _productFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Product Details'),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load this product.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(_loadProduct);
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final product = snapshot.data!;

        final images = product.images
            .where((image) => image.trim().isNotEmpty)
            .toList();

        if (images.isEmpty && product.thumbnail.trim().isNotEmpty) {
          images.add(product.thumbnail);
        }

        return Scaffold(
          appBar: AppBar(
            actions: [
              BlocBuilder<WishlistCubit, List<Product>>(
                builder: (context, saved) {
                  final isSaved =
                      saved.any((item) => item.id == product.id);

                  return IconButton(
                    tooltip: isSaved
                        ? 'Remove from wishlist'
                        : 'Add to wishlist',
                    onPressed: () async {
                      await context
                          .read<WishlistCubit>()
                          .toggle(product);

                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isSaved
                                ? 'Removed from wishlist'
                                : 'Added to wishlist',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      isSaved
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: isSaved ? Colors.red : null,
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Shopping cart',
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => context.push('/cart'),
              ),
              IconButton(
                tooltip: 'Share product',
                icon: const Icon(Icons.share),
                onPressed: () async {
                  try {
                    await _shareProduct(product);
                  } catch (error) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Unable to share product: $error',
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),

          body: ListView(
            children: [
              SizedBox(
                height: 280,
                child: images.isEmpty
                    ? const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 60,
                        ),
                      )
                    : PageView.builder(
                        itemCount: images.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentImageIndex = index;
                          });
                        },
                        itemBuilder: (_, index) {
                          return Hero(
                            tag: index == 0
                                ? 'product-${product.id}'
                                : 'product-${product.id}-$index',
                            child: CachedNetworkImage(
                              imageUrl: images[index],
                              fit: BoxFit.contain,
                              placeholder: (_, __) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (_, __, ___) =>
                                  const Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 50,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              if (images.length > 1)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      images.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentImageIndex == index ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentImageIndex == index
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '★ ${product.rating} • '
                      '${product.stock} in stock • '
                      '${product.brand}',
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Description',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(product.description),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Customer Reviews',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '${product.reviews.length} reviews',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (product.reviews.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(Icons.rate_review_outlined),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'No customer reviews are available '
                                  'for this product yet.',
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...product.reviews.map(
                        (review) => Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const CircleAvatar(
                                      child: Icon(Icons.person_outline),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        review.reviewerName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${review.rating}/5',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 18,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(review.comment),
                                if (review.date.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    review.date.split('T').first,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          await context.read<CartCubit>().add(product);

                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Added to cart successfully'),
                            ),
                          );
                        } catch (error) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$error')),
                          );
                        }
                      },
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Add to Cart'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        try {
                          await context.read<CartCubit>().add(product);

                          if (!context.mounted) return;

                          context.go('/checkout');
                        } catch (error) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Unable to buy product: $error',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: const Text('Buy Now'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
