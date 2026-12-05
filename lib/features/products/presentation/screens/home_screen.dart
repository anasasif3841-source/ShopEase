
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/rendering.dart';
import 'package:shimmer/shimmer.dart';
import 'package:go_router/go_router.dart';

import '../../../../injection/injection_container.dart';
import '../../../cart/presentation/cart_cubit.dart';
import '../../../wishlist/presentation/wishlist_cubit.dart';
import '../../domain/product.dart';
import '../bloc/products_cubit.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<ProductsCubit>()..load(),
        child: const _HomeView(),
      );
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  bool _filtersExpanded = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addToCart(Product product) async {
    await context.read<CartCubit>().add(product);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.title} added to cart'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Widget _promoBanners(ProductsCubit cubit) {
    final banners = [
      (
        title: 'Welcome to ShopEase',
        subtitle: 'Discover products you will love.',
        button: 'Explore Products',
        colors: [Colors.deepPurple, Colors.indigo],
        icon: Icons.shopping_bag_outlined,
      ),
      (
        title: 'Find Your Favorites',
        subtitle: 'Browse our collection of products.',
        button: 'Shop Now',
        colors: [Colors.teal, Colors.green],
        icon: Icons.favorite_outline,
      ),
      (
        title: 'Easy Shopping',
        subtitle: 'Enjoy convenient Cash on Delivery.',
        button: 'Start Shopping',
        colors: [Colors.deepOrange, Colors.orange],
        icon: Icons.local_shipping_outlined,
      ),
    ];

    return SizedBox(
      height: 155,
      child: PageView.builder(
        itemCount: banners.length,
        controller: PageController(viewportFraction: 0.94),
        itemBuilder: (context, index) {
          final banner = banners[index];

          return Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 8,
            ),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: banner.colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        banner.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        banner.subtitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 32,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: banner.colors.first,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                          ),
                          onPressed: () {
                            cubit.resetFilters();
                            setState(() => _filtersExpanded = true);
                          },
                          child: Text(
                            banner.button,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  banner.icon,
                  color: Colors.white.withValues(alpha: 0.9),
                  size: 65,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _productSection(
    String title,
    String subtitle,
    List<Product> products,
  ) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 250,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];

              return SizedBox(
                width: 175,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: ProductCard(
                    product: product,
                    onTap: () => context.go(
                      '/product/${product.id}',
                    ),
                    onAdd: () => _addToCart(product),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ShopEase',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          BlocBuilder<WishlistCubit, List<Product>>(
            builder: (_, saved) => IconButton(
              tooltip: 'Wishlist',
              onPressed: () => context.push('/wishlist'),
              icon: Badge(
                label: Text('${saved.length}'),
                child: const Icon(Icons.favorite_border),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Orders',
            onPressed: () => context.push('/orders'),
            icon: const Icon(Icons.receipt_long),
          ),
          BlocBuilder<CartCubit, int>(
            builder: (_, count) => IconButton(
              tooltip: 'Cart ($count)',
              onPressed: () => context.push('/cart'),
              icon: Badge(
                label: Text('$count'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          if (state.loading && state.products.isEmpty) {
            return GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: .88,
                crossAxisSpacing: 9,
                mainAxisSpacing: 9,
              ),
              itemCount: 6,
              itemBuilder: (_, __) => Shimmer.fromColors(
                baseColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                highlightColor: Theme.of(context).colorScheme.surface,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      const Expanded(
                        child: ColoredBox(color: Colors.white),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          children: [
                            Container(
                              height: 12,
                              width: double.infinity,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 12,
                              width: 90,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          if (state.error.isNotEmpty && state.products.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 42),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load products.\n${state.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: cubit.load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final featuredProducts = List<Product>.from(state.products)
            ..sort((a, b) => b.rating.compareTo(a.rating));

          final newArrivals = List<Product>.from(state.products)
            ..sort((a, b) => b.id.compareTo(a.id));

          return Column(
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                      child: Row(
                        children: [
                          Expanded(
                            flex: _filtersExpanded ? 10 : 8,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              height: _filtersExpanded ? 52 : 44,
                              child: TextField(
                                controller: _searchController,
                                onChanged: cubit.search,
                                decoration: InputDecoration(
                                  hintText: 'Search products',
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: state.query.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.close),
                                          onPressed: () {
                                            _searchController.clear();
                                            cubit.search('');
                                          },
                                        )
                                      : null,
                                  filled: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (!_filtersExpanded) ...[
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              tooltip: 'Show filters',
                              onPressed: () => setState(
                                () => _filtersExpanded = true,
                              ),
                              icon: const Icon(Icons.tune),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_filtersExpanded) ...[
                      SizedBox(
                        height: 42,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: ChoiceChip(
                                label: const Text('All'),
                                selected: state.category.isEmpty,
                                onSelected: (_) =>
                                    cubit.selectCategory(''),
                              ),
                            ),
                            ...state.categories.map(
                              (category) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: ChoiceChip(
                                  label: Text(category),
                                  selected: state.category == category,
                                  onSelected: (_) =>
                                      cubit.selectCategory(category),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                        child: Row(
                          children: [
                            const Text(
                              'Min price',
                              style: TextStyle(fontSize: 12),
                            ),
                            Expanded(
                              child: Slider(
                                value: state.minPrice
                                    .clamp(0, 990)
                                    .toDouble(),
                                min: 0,
                                max: 990,
                                onChanged: cubit.setMinPrice,
                              ),
                            ),
                            Text(
                              '\$${state.minPrice.toStringAsFixed(0)}',
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                        child: Row(
                          children: [
                            const Text(
                              'Max price',
                              style: TextStyle(fontSize: 12),
                            ),
                            Expanded(
                              child: Slider(
                                value: state.maxPrice
                                    .clamp(10, 1000)
                                    .toDouble(),
                                min: 10,
                                max: 1000,
                                onChanged: cubit.setPrice,
                              ),
                            ),
                            DropdownButton<String>(
                              value: state.sort,
                              underline: const SizedBox.shrink(),
                              items: const [
                                DropdownMenuItem(
                                  value: 'default',
                                  child: Text('Default'),
                                ),
                                DropdownMenuItem(
                                  value: 'price_low',
                                  child: Text('Price ↑'),
                                ),
                                DropdownMenuItem(
                                  value: 'price_high',
                                  child: Text('Price ↓'),
                                ),
                                DropdownMenuItem(
                                  value: 'rating',
                                  child: Text('Rating'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  cubit.setSort(value);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
                        child: Row(
                          children: [
                            const Text(
                              'Min rating',
                              style: TextStyle(fontSize: 12),
                            ),
                            Expanded(
                              child: Slider(
                                value: state.minRating,
                                min: 0,
                                max: 5,
                                divisions: 5,
                                onChanged: cubit.setRating,
                              ),
                            ),
                            Text(state.minRating.toStringAsFixed(0)),
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: cubit.resetFilters,
                          icon: const Icon(Icons.refresh, size: 17),
                          label: const Text('Reset filters'),
                        ),
                      ),
                    ] else
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
                        child: Row(
                          children: [
                            Text(
                              state.category.isEmpty
                                  ? 'All products'
                                  : state.category,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () => setState(
                                () => _filtersExpanded = true,
                              ),
                              icon: const Icon(Icons.tune, size: 16),
                              label: const Text('Filters'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              Expanded(
                child: NotificationListener<UserScrollNotification>(
                  onNotification: (notification) {
                    if (notification.direction == ScrollDirection.reverse &&
                        _filtersExpanded) {
                      setState(() => _filtersExpanded = false);
                    } else if (notification.direction ==
                            ScrollDirection.forward &&
                        !_filtersExpanded) {
                      setState(() => _filtersExpanded = true);
                    }
                    return false;
                  },
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _promoBanners(cubit),

                            _productSection(
                              'Featured Products',
                              'Our highest-rated products',
                              featuredProducts.take(6).toList(),
                            ),

                            _productSection(
                              'New Arrivals',
                              'Recently listed products',
                              newArrivals.take(6).toList(),
                            ),

                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                16,
                                14,
                                8,
                              ),
                              child: Text(
                                'All Products',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (state.visibleProducts.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(
                              'No products match your filters',
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(10, 0, 10, 16),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: .88,
                              crossAxisSpacing: 9,
                              mainAxisSpacing: 9,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final product =
                                    state.visibleProducts[index];

                                return ProductCard(
                                  product: product,
                                  onTap: () => context.push(
                                    '/product/${product.id}',
                                  ),
                                  onAdd: () => _addToCart(product),
                                );
                              },
                              childCount: state.visibleProducts.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
