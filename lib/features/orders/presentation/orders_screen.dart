
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../injection/injection_container.dart';
import 'orders_cubit.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrdersCubit>()..refresh(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
        ),
        body: BlocBuilder<OrdersCubit, List<Map<String, dynamic>>>(
          builder: (context, orders) {
            if (orders.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No orders yet',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text('Your orders will appear here.'),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                 await context.read<OrdersCubit>().refresh();
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: orders.length,
                itemBuilder: (_, index) {
                  final order = orders[index];

                  final orderId =
                      order['id']?.toString() ?? 'Unknown';

                  final total =
                      _number(order['total']);

                  final subtotal =
                      _number(order['subtotal'], fallback: total);

                  final discount =
                      _number(order['discount']);

                  final couponCode =
                      order['couponCode']?.toString() ?? '';

                  final rawItems = order['items'];
                  final items = rawItems is List ? rawItems : [];

                  final rawTimeline = order['timeline'];
                  final steps =
                      rawTimeline is List ? rawTimeline : [];

                  final date = DateTime.tryParse(
                    order['createdAt']?.toString() ?? '',
                  );

                  final status =
                      order['status']?.toString() ?? 'Order placed';

                  final shortId = orderId.length >= 8
                      ? orderId.substring(0, 8)
                      : orderId;

                  return Card(
                    clipBehavior: Clip.antiAlias,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      initiallyExpanded: index == 0,
                      leading: const Icon(Icons.receipt_long_outlined),
                      title: Text(
                        'Order #$shortId',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '\$${total.toStringAsFixed(2)} • $status',
                      ),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        _infoRow(
                          'Payment Method',
                          order['method']?.toString() ??
                              'Cash on Delivery',
                        ),
                        _infoRow(
                          'Delivery Address',
                          order['address']?.toString() ??
                              'Not available',
                        ),
                        if (date != null)
                          _infoRow(
                            'Order Date',
                            _formatDate(date),
                          ),

                        const Divider(height: 24),

                        _sectionTitle('Order Summary'),

                        _priceRow('Subtotal', subtotal),

                        if (couponCode.isNotEmpty)
                          _infoRow('Coupon Code', couponCode),

                        _priceRow(
                          'Discount',
                          -discount,
                          color: Colors.green,
                        ),

                        const Divider(),

                        _priceRow(
                          'Final Total',
                          total,
                          bold: true,
                        ),

                        const Divider(height: 24),

                        _sectionTitle('Order Items'),

                        if (items.isEmpty)
                          const Text('No item details available.')
                        else
                          ...items.map((item) {
                            if (item is! Map) {
                              return const SizedBox.shrink();
                            }

                            final product =
                                Map<String, dynamic>.from(item);

                            final price = _number(product['price']);
                            final quantity =
                                _integer(product['quantity'], fallback: 1);

                            final title =
                                product['title']?.toString() ?? 'Product';

                            return ListTile(
                              dense: true,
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

                        _sectionTitle('Order Status Timeline'),

                        const SizedBox(height: 12),

                        if (steps.isEmpty)
                          _timelineStep(
                            status,
                            completed: true,
                            isLast: true,
                          )
                        else
                          ...steps.asMap().entries.map((entry) {
                            final value = entry.value;

                            String stepStatus;
                            bool completed;
                            String? stepDate;

                            if (value is Map) {
                              final step =
                                  Map<String, dynamic>.from(value);

                              stepStatus =
                                  step['status']?.toString() ??
                                      'Order update';

                              completed =
                                  step['completed'] == true;

                              stepDate = step['date']?.toString();
                            } else {
                              // پرانے Orders کی Timeline کے لیے
                              stepStatus = value.toString();
                              completed = true;
                            }

                            return _timelineStep(
                              stepStatus,
                              completed: completed,
                              date: stepDate,
                              isLast: entry.key == steps.length - 1,
                            );
                          }),

                        const SizedBox(height: 12),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Current Status: $status',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  static double _number(
    dynamic value, {
    double fallback = 0,
  }) {
    if (value is num && value.isFinite) {
      return value.toDouble();
    }
    return fallback;
  }

  static int _integer(
    dynamic value, {
    int fallback = 0,
  }) {
    if (value is num) return value.toInt();
    return fallback;
  }

  static String _formatDate(DateTime date) {
    final local = date.toLocal();

    String two(int value) => value.toString().padLeft(2, '0');

    return '${two(local.day)}/${two(local.month)}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  static Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  static Widget _timelineStep(
    String title, {
    required bool completed,
    String? date,
    bool isLast = false,
  }) {
    final color = completed ? Colors.green : Colors.grey;

    final parsedDate = date == null ? null : DateTime.tryParse(date);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                Icon(
                  completed
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  size: 19,
                  color: color,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Colors.grey.withValues(alpha: 0.35),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: completed
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: completed ? null : Colors.grey,
                    ),
                  ),
                  if (parsedDate != null)
                    Text(
                      _formatDate(parsedDate),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  static Widget _priceRow(
    String label,
    double amount, {
    bool bold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight:
                  bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 16 : 14,
            ),
          ),
          Text(
            '${amount < 0 ? '-' : ''}\$${amount.abs().toStringAsFixed(2)}',
            style: TextStyle(
              color: color,
              fontWeight:
                  bold ? FontWeight.bold : FontWeight.w500,
              fontSize: bold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
