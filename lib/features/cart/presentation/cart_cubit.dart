import 'package:flutter_bloc/flutter_bloc.dart';
import '../../products/domain/product.dart';
import '../data/cart_repository.dart';

class CartCubit extends Cubit<int> {
  CartCubit(this.repository) : super(repository.count);
  final CartRepository repository;

  Future<void> add(Product product) async {
    await repository.add(product);
    emit(repository.count);
  }

  Future<void> setQuantity(int id, int quantity) async {
    await repository.quantity(id, quantity);
    emit(repository.count);
  }

  Future<void> remove(int id) async {
    await repository.remove(id);
    emit(repository.count);
  }

  Future<void> clear() async {
    await repository.clear();
    emit(0);
  }
}
