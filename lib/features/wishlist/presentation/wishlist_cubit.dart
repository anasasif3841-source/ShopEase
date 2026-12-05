import 'package:flutter_bloc/flutter_bloc.dart';
import '../../products/domain/product.dart';
import '../data/wishlist_repository.dart';

class WishlistCubit extends Cubit<List<Product>> {
  WishlistCubit(this.repository) : super(repository.products);
  final WishlistRepository repository;
  Future<void> toggle(Product p) async { await repository.toggle(p); emit(repository.products); }
}
