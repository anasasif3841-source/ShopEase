
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cart/data/cart_repository.dart';
import '../../orders/data/orders_repository.dart';

class CheckoutCubit extends Cubit<String> {
  CheckoutCubit(this.orders) : super('idle');

  final OrdersRepository orders;

  bool _isProcessing = false;

  double _expectedDiscount(
    String couponCode,
    double subtotal,
  ) {
    switch (couponCode.trim().toUpperCase()) {
      case 'SAVE10':
        return subtotal * 0.10;

      case 'WELCOME15':
        return subtotal * 0.15;

      default:
        return 0;
    }
  }

  Future<void> checkout({
    required String address,
    required List<Map<String, dynamic>> items,
    required double total,
    required CartRepository cart,
    String couponCode = '',
    double? subtotal,
    double discount = 0,
  }) async {
    if (_isProcessing) return;

    if (items.isEmpty) {
      emit('error:Your cart is empty.');
      return;
    }

    final deliveryAddress = address.trim();

    if (deliveryAddress.length < 8) {
      emit('error:Please enter a complete delivery address.');
      return;
    }

    final actualSubtotal = subtotal ?? (total + discount);

    if (!total.isFinite ||
        !actualSubtotal.isFinite ||
        !discount.isFinite ||
        total < 0 ||
        actualSubtotal < 0 ||
        discount < 0 ||
        discount > actualSubtotal ||
        (actualSubtotal - discount - total).abs() > 0.01) {
      emit('error:Invalid order amount or discount.');
      return;
    }

    double calculatedSubtotal = 0;

    try {
      for (final item in items) {
        final price = (item['price'] as num).toDouble();
        final quantity = (item['quantity'] as num).toInt();
        final id = (item['id'] as num).toInt();

        if (!price.isFinite ||
            price < 0 ||
            quantity <= 0 ||
            id <= 0) {
          emit('error:Invalid product information in your cart.');
          return;
        }

        calculatedSubtotal += price * quantity;
      }
    } catch (_) {
      emit('error:Invalid product information in your cart.');
      return;
    }

    if (!calculatedSubtotal.isFinite ||
        (calculatedSubtotal - actualSubtotal).abs() > 0.01) {
      emit('error:Cart total has changed. Please review your cart.');
      return;
    }

    final normalizedCoupon = couponCode.trim().toUpperCase();
    final expectedDiscount = _expectedDiscount(
      normalizedCoupon,
      actualSubtotal,
    );

    if ((expectedDiscount - discount).abs() > 0.01) {
      emit('error:Invalid coupon code or discount.');
      return;
    }

    if (discount > 0 && normalizedCoupon.isEmpty) {
      emit('error:Please apply a valid coupon code.');
      return;
    }

    if (discount == 0 && normalizedCoupon.isNotEmpty) {
      emit('error:Invalid coupon code.');
      return;
    }

    _isProcessing = true;
    emit('processing');

    try {
      await orders.create(
        items: items,
        subtotal: actualSubtotal,
        discount: discount,
        total: total,
        couponCode: discount > 0 ? normalizedCoupon : '',
        method: 'Cash on Delivery',
        address: deliveryAddress,
      );

      await cart.clear();

      emit('success');
    } catch (error) {
      emit('error:Unable to place your order. Please try again.');
    } finally {
      _isProcessing = false;
    }
  }
}
