
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../injection/injection_container.dart';
import '../data/cart_repository.dart';
import 'cart_cubit.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _couponController =
      TextEditingController();

  String _appliedCoupon = '';
  double _discountRate = 0;

  double _discount(double total) => total * _discountRate;

  void _applyCoupon() {
    final code = _couponController.text.trim().toUpperCase();

    double rate = 0;

    if (code == 'SAVE10') {
      rate = 0.10;
    } else if (code == 'WELCOME15') {
      rate = 0.15;
    }

    if (rate == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid coupon code'),
        ),
      );
      return;
    }

    setState(() {
      _appliedCoupon = code;
      _discountRate = rate;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$code applied successfully!'),
      ),
    );
  }

  void _removeCoupon() {
    setState(() {
      _appliedCoupon = '';
      _discountRate = 0;
      _couponController.clear();
    });
  }

  Future<void> _removeItem(
    int id,
    CartCubit cubit,
    CartRepository repository,
  ) async {
    await cubit.remove(id);

    if (!mounted) return;

    if (repository.items.isEmpty) {
      _removeCoupon();
    }
  }

  Future<void> _clearCart(CartCubit cubit) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Cart?'),
        content: const Text(
          'Are you sure you want to remove all items?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await cubit.clear();

      if (mounted) {
        _removeCoupon();
      }
    }
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repository = getIt<CartRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          BlocBuilder<CartCubit, int>(
            builder: (context, count) {
              if (count == 0) {
                return const SizedBox.shrink();
              }

              return IconButton(
                tooltip: 'Clear cart',
                onPressed: () => _clearCart(
                  context.read<CartCubit>(),
                ),
                icon: const Icon(
                  Icons.delete_sweep_outlined,
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, int>(
        builder: (context, count) {
          final items = repository.items;
          final subtotal = repository.total;
          final discount = _discount(subtotal);
          final finalTotal = subtotal - discount;

          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 75,
                      color: Theme.of(context)
                          .colorScheme
                          .primary,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Your cart is empty',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add some products to continue shopping.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => context.go('/'),
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: const Text('Continue Shopping'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 18),
                  itemBuilder: (context, index) {
                    final item = items[index];

                    final id = (item['id'] as num).toInt();
                    final quantity =
                        (item['quantity'] as num).toInt();
                    final price =
                        (item['price'] as num).toDouble();

                    return Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl:
                                item['thumbnail']?.toString() ??
                                    '',
                            width: 72,
                            height: 82,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              width: 72,
                              height: 82,
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                            errorWidget: (_, __, ___) =>
                                const SizedBox(
                              width: 72,
                              height: 82,
                              child: Icon(
                                Icons.image_not_supported_outlined,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title']?.toString() ??
                                    'Product',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '\$${price.toStringAsFixed(2)} each',
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _quantityButton(
                                    icon: Icons.remove,
                                    onPressed: () {
                                      context
                                          .read<CartCubit>()
                                          .setQuantity(
                                            id,
                                            quantity - 1,
                                          );

                                      if (quantity <= 1) {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          if (mounted &&
                                              repository.items.isEmpty) {
                                            _removeCoupon();
                                          }
                                        });
                                      }
                                    },
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      '$quantity',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  _quantityButton(
                                    icon: Icons.add,
                                    onPressed: () {
                                      context
                                          .read<CartCubit>()
                                          .setQuantity(
                                            id,
                                            quantity + 1,
                                          );
                                    },
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'Remove item',
                                    visualDensity:
                                        VisualDensity.compact,
                                    onPressed: () => _removeItem(
                                      id,
                                      context.read<CartCubit>(),
                                      repository,
                                    ),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponController,
                              textCapitalization:
                                  TextCapitalization.characters,
                              decoration: const InputDecoration(
                                hintText: 'Enter coupon code',
                                prefixIcon: Icon(
                                  Icons.discount_outlined,
                                ),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: _appliedCoupon.isEmpty
                                ? _applyCoupon
                                : null,
                            child: const Text('Apply'),
                          ),
                        ],
                      ),

                      if (_appliedCoupon.isNotEmpty)
                        Padding(
                          padding:
                              const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '$_appliedCoupon applied',
                                  style: const TextStyle(
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _removeCoupon,
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        ),

                      const Divider(height: 22),

                      _priceRow('Subtotal', subtotal),

                      if (discount > 0)
                        _priceRow(
                          'Discount',
                          -discount,
                          color: Colors.green,
                        ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${finalTotal.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            final uri = Uri(
                              path: '/checkout',
                              queryParameters: {
                                if (_appliedCoupon.isNotEmpty)
                                  'coupon': _appliedCoupon,
                              },
                            );

                            context.push(uri.toString());
                          },
                          icon: const Icon(
                            Icons.lock_outline,
                          ),
                          label: const Text(
                            'Proceed to checkout',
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

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 30,
      height: 30,
      child: IconButton(
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: Icon(icon, size: 19),
      ),
    );
  }

  Widget _priceRow(
    String title,
    double amount, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            '${amount < 0 ? '-' : ''}\$${amount.abs().toStringAsFixed(2)}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
