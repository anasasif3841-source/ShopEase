import 'product.dart';

abstract class ProductsRepository {
  Future<List<Product>> getProducts({String? query, String? category});
  Future<List<String>> getCategories();
  Future<Product> getProduct(int id);
}
