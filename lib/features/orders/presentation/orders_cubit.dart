
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/orders_repository.dart';

class OrdersCubit extends Cubit<List<Map<String, dynamic>>> {
  OrdersCubit(this.repository) : super(repository.all);

  final OrdersRepository repository;

  Future<void> refresh() async {
    if (isClosed) return;
    emit(repository.all);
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
    await repository.create(
      items: items,
      total: total,
      subtotal: subtotal,
      discount: discount,
      method: method,
      address: address,
      couponCode: couponCode,
    );

    await refresh();
  }
}
