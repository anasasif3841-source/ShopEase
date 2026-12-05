
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../injection/injection_container.dart';
import '../../cart/data/cart_repository.dart';
import '../../cart/presentation/cart_cubit.dart';
import 'checkout_cubit.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CheckoutCubit>(),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView();

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _addresses = Hive.box('addresses');

  List<String> get savedAddresses =>
      _addresses.values.map((value) => value.toString()).toList();

  String get couponCode =>
      (GoRouterState.of(context).uri.queryParameters['coupon'] ?? '')
          .trim()
          .toUpperCase();

  double _calculateDiscount(double subtotal) {
    switch (couponCode) {
      case 'SAVE10':
        return subtotal * 0.10;
      case 'WELCOME15':
        return subtotal * 0.15;
      default:
        return 0;
    }
  }

  String? _validateAddress(String? value) {
    final address = value?.trim() ?? '';

    if (address.isEmpty) {
      return 'Please enter your delivery address.';
    }

    if (address.length < 8) {
      return 'Please enter a complete address.';
    }

    return null;
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _saveAddress() async {
    final value = _address.text.trim();

    if (value.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a complete address first.'),
        ),
      );
      return;
    }

    final existing = savedAddresses;

    for (int i = existing.length - 1; i >= 0; i--) {
      if (existing[i].toLowerCase() == value.toLowerCase()) {
        await _addresses.deleteAt(i);
      }
    }

    await _addresses.add(value);

    if (!mounted) return;

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Address saved successfully.')),
    );
  }

  Future<void> _editAddress(int index, String current) async {
    final controller = TextEditingController(text: current);

    final updated = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit address'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter complete address',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              controller.text.trim(),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (updated == null || !mounted) return;

    if (updated.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid address.'),
        ),
      );
      return;
    }

    final existing = savedAddresses;

    for (int i = existing.length - 1; i >= 0; i--) {
      if (i != index &&
          existing[i].toLowerCase() == updated.toLowerCase()) {
        await _addresses.deleteAt(i);
      }
    }

    final adjustedIndex = index -
        existing.asMap().entries.where(
          (entry) =>
              entry.key > index &&
              entry.value.toLowerCase() == updated.toLowerCase(),
        ).length;

    if (adjustedIndex >= 0 && adjustedIndex < _addresses.length) {
      await _addresses.putAt(adjustedIndex, updated);
    }

    if (!mounted) return;

    setState(() {
      _address.text = updated;
    });
  }

  Future<void> _deleteAddress(int index) async {
    final addresses = savedAddresses;
    final deletedAddress =
        index >= 0 && index < addresses.length ? addresses[index] : '';

    await _addresses.deleteAt(index);

    if (!mounted) return;

    setState(() {
      if (_address.text.trim() == deletedAddress) {
        _address.clear();
      }
    });
  }

  void _selectAddress(String value) {
    setState(() {
      _address.text = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = getIt<CartRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: BlocListener<CheckoutCubit, String>(
        listener: (context, state) {
          if (state == 'success') {
            context.read<CartCubit>().clear();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Order placed successfully!'),
              ),
            );

            context.go('/orders');
          } else if (state.startsWith('error:')) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.substring(6)),
              ),
            );
          }
        },
        child: BlocBuilder<CartCubit, int>(
          builder: (context, count) {
            final items = cart.items;
            final subtotal = cart.total;
            final appliedDiscount = _calculateDiscount(subtotal);
            final finalTotal = subtotal - appliedDiscount;

            if (items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shopping_cart_outlined,
                      size: 65,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Your cart is empty',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Continue Shopping'),
                    ),
                  ],
                ),
              );
            }

            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Delivery address',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _address,
                    validator: _validateAddress,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Enter complete delivery address',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _saveAddress,
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('Save address'),
                    ),
                  ),

                  if (savedAddresses.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Saved addresses',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),

                    ...savedAddresses.asMap().entries.map(
                      (entry) {
                        final selected =
                            _address.text.trim() == entry.value;

                        return Card(
                          child: ListTile(
                            leading: Icon(
                              selected
                                  ? Icons.radio_button_checked
                                  : Icons.location_on_outlined,
                              color: selected
                                  ? Theme.of(context).colorScheme.primary
                                  : null,
                            ),
                            title: Text(
                              entry.value,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _selectAddress(entry.value),
                            trailing: PopupMenuButton<String>(
                              onSelected: (action) {
                                if (action == 'edit') {
                                  _editAddress(entry.key, entry.value);
                                } else if (action == 'delete') {
                                  _deleteAddress(entry.key);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  const SizedBox(height: 22),

                  Text(
                    'Order Summary',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),

                  ...items.map((item) {
                    final title =
                        item['title']?.toString() ?? 'Product';
                    final quantity =
                        (item['quantity'] as num).toInt();
                    final price =
                        (item['price'] as num).toDouble();

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text('Quantity: $quantity'),
                      trailing: Text(
                        '\$${(price * quantity).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }),

                  const Divider(height: 24),

                  Text(
                    'Payment method',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.payments_outlined),
                    title: Text('Cash on Delivery'),
                    subtitle: Text(
                      'Pay when your order arrives.',
                    ),
                  ),

                  const Divider(),

                  if (couponCode.isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        appliedDiscount > 0
                            ? Icons.discount_outlined
                            : Icons.info_outline,
                        color: appliedDiscount > 0
                            ? Colors.green
                            : Colors.orange,
                      ),
                      title: Text('Coupon: $couponCode'),
                      subtitle: Text(
                        appliedDiscount > 0
                            ? 'Coupon discount applied'
                            : 'Invalid coupon code',
                      ),
                      trailing: Text(
                        '-\$${appliedDiscount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: appliedDiscount > 0
                              ? Colors.green
                              : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  _priceRow('Subtotal', subtotal),

                  if (appliedDiscount > 0)
                    _priceRow(
                      'Discount',
                      -appliedDiscount,
                      color: Colors.green,
                    ),

                  const Divider(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Final total',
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

                  const SizedBox(height: 20),

                  BlocBuilder<CheckoutCubit, String>(
                    builder: (context, state) {
                      final processing = state == 'processing';

                      return SizedBox(
                        height: 50,
                        child: FilledButton.icon(
                          onPressed: processing
                              ? null
                              : () {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }

                                  context
                                      .read<CheckoutCubit>()
                                      .checkout(
                                        address: _address.text.trim(),
                                        items: items,
                                        subtotal: subtotal,
                                        discount: appliedDiscount,
                                        total: finalTotal,
                                        cart: cart,
                                        couponCode: appliedDiscount > 0
                                            ? couponCode
                                            : '',
                                      );
                                },
                          icon: processing
                              ? const SizedBox(
                                  width: 19,
                                  height: 19,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.check_circle_outline),
                          label: Text(
                            processing
                                ? 'Placing order...'
                                : 'Place Order',
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _priceRow(
    String title,
    double amount, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
