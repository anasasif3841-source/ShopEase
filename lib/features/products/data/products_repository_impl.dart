
import '../../../core/network/dio_client.dart';
import '../domain/product.dart';
import '../domain/products_repository.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl(this.client);

  final DioClient client;

  @override
  Future<List<Product>> getProducts({
    String? query,
    String? category,
  }) async {
    final searchQuery = query?.trim() ?? '';
    final selectedCategory = category?.trim() ?? '';

    final String path;

    if (searchQuery.isNotEmpty) {
      path = '/products/search';
    } else if (selectedCategory.isNotEmpty) {
      path =
          '/products/category/${Uri.encodeComponent(selectedCategory)}';
    } else {
      path = '/products';
    }

    final response = await client.dio.get(
      path,
      queryParameters: {
        if (searchQuery.isNotEmpty) 'q': searchQuery,
        'limit': 0,
      },
    );

    final responseData =
        Map<String, dynamic>.from(response.data as Map);

    final rawProducts = responseData['products'] as List? ?? [];

    var products = rawProducts.map((item) {
      return Product.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();

    // Apply category filter locally when search is also active.
    if (searchQuery.isNotEmpty && selectedCategory.isNotEmpty) {
      products = products
          .where((product) => product.category == selectedCategory)
          .toList();
    }

    return products;
  }

  @override
  Future<List<String>> getCategories() async {
    final response = await client.dio.get('/products/category-list');

    final data = response.data as List;

    return data.map((item) => item.toString()).toList();
  }

  @override
  Future<Product> getProduct(int id) async {
    final response = await client.dio.get('/products/$id');

    return Product.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
