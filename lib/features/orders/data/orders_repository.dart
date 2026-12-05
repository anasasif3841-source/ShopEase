
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

class OrdersRepository {
  OrdersRepository(this.box);

  final Box box;

  List<Map<String, dynamic>> get all {
    final orders = <Map<String, dynamic>>[];

    for (final value in box.values) {
      if (value is! Map) continue;

      try {
        orders.add(Map<String, dynamic>.from(value));
      } catch (_) {
        continue;
      }
    }

    return orders.reversed.toList();
  }

  Future<void> create({
    required List<Map<String, dynamic>> items,
    required double total,
    required double subtotal,
    required double discount,
    required String method,
    required String address,
    String couponCode = '',
  }) async {
    if (items.isEmpty) {
      throw ArgumentError('Cannot create an empty order.');
    }

    if (!total.isFinite ||
        !subtotal.isFinite ||
        !discount.isFinite ||
        total < 0 ||
        subtotal < 0 ||
        discount < 0 ||
        discount > subtotal ||
        (subtotal - discount - total).abs() > 0.01) {
      throw ArgumentError('Invalid order amounts.');
    }

    if (address.trim().length < 8) {
      throw ArgumentError('A valid delivery address is required.');
    }

    if (method.trim().isEmpty) {
      throw ArgumentError('Payment method is required.');
    }

    final orderItems = <Map<String, dynamic>>[];

    for (final item in items) {
      final price = (item['price'] as num?)?.toDouble();
      final quantity = (item['quantity'] as num?)?.toInt();
      final id = (item['id'] as num?)?.toInt();

      if (price == null ||
          quantity == null ||
          id == null ||
          !price.isFinite ||
          price < 0 ||
          quantity <= 0 ||
          id <= 0) {
        throw ArgumentError('Invalid product in order.');
      }

      orderItems.add(Map<String, dynamic>.from(item));
    }

    final normalizedCoupon = couponCode.trim().toUpperCase();

    final id = const Uuid().v4();
    final now = DateTime.now();

    await box.put(id, {
      'id': id,
      'items': orderItems,
      'subtotal': subtotal,
      'discount': discount,
      'total': total,
      'method': method.trim(),
      'address': address.trim(),
      'couponCode': normalizedCoupon,
      'status': 'Order placed',
      'createdAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
      'timeline': [
        {
          'status': 'Order placed',
          'date': now.toIso8601String(),
          'completed': true,
        },
        {
          'status': 'Confirmed',
          'completed': false,
        },
        {
          'status': 'Packed',
          'completed': false,
        },
        {
          'status': 'Shipped',
          'completed': false,
        },
        {
          'status': 'Delivered',
          'completed': false,
        },
      ],
    });
  }

  Future<void> updateStatus(
    String orderId,
    String newStatus,
  ) async {
    final order = box.get(orderId);

    if (order is! Map) {
      throw StateError('Order not found.');
    }

    final updated = Map<String, dynamic>.from(order);

    final timeline = (updated['timeline'] as List?)
            ?.map((entry) {
              if (entry is Map) {
                return Map<String, dynamic>.from(entry);
              }

              return <String, dynamic>{
                'status': entry.toString(),
                'completed': true,
              };
            })
            .toList() ??
        [];

    final now = DateTime.now().toIso8601String();

    final existingIndex = timeline.indexWhere(
      (entry) => entry['status'] == newStatus,
    );

    if (existingIndex >= 0) {
      timeline[existingIndex]['completed'] = true;
      timeline[existingIndex]['date'] ??= now;
    } else {
      timeline.add({
        'status': newStatus,
        'date': now,
        'completed': true,
      });
    }

    updated['status'] = newStatus;
    updated['timeline'] = timeline;
    updated['updatedAt'] = now;

    await box.put(orderId, updated);
  }

  Future<void> delete(String orderId) async {
    await box.delete(orderId);
  }
}
