
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/product.dart';
import '../../domain/products_repository.dart';

class ProductsState {
  const ProductsState({
    this.loading = false,
    this.products = const [],
    this.categories = const [],
    this.error = '',
    this.query = '',
    this.category = '',
    this.minPrice = 0,
    this.maxPrice = 1000,
    this.minRating = 0,
    this.sort = 'default',
  });

  final bool loading;
  final List<Product> products;
  final List<String> categories;
  final String error;
  final String query;
  final String category;
  final String sort;
  final double minPrice;
  final double maxPrice;
  final double minRating;

  List<Product> get visibleProducts {
    final list = products.where((product) {
      return product.price >= minPrice &&
          product.price <= maxPrice &&
          product.rating >= minRating;
    }).toList();

    switch (sort) {
      case 'price_low':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;

      case 'price_high':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;

      case 'rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }

    return list;
  }
}

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this.repository) : super(const ProductsState());

  final ProductsRepository repository;

  int _requestId = 0;
  Timer? _searchDebounce;

  Future<void> load() async {
    _searchDebounce?.cancel();

    final requestId = ++_requestId;
    final current = state;

    emit(_copy(
      loading: true,
      error: '',
      clearError: true,
    ));

    try {
      final results = await Future.wait([
        repository.getProducts(
          query: current.query,
          category:
              current.category.isEmpty ? null : current.category,
        ),
        repository.getCategories(),
      ]);

      if (isClosed || requestId != _requestId) return;

      emit(ProductsState(
        loading: false,
        products: results[0] as List<Product>,
        categories: results[1] as List<String>,
        query: current.query,
        category: current.category,
        minPrice: current.minPrice,
        maxPrice: current.maxPrice,
        minRating: current.minRating,
        sort: current.sort,
      ));
    } catch (e) {
      if (isClosed || requestId != _requestId) return;

      emit(ProductsState(
        loading: false,
        error: e.toString(),
        products: current.products,
        categories: current.categories,
        query: current.query,
        category: current.category,
        minPrice: current.minPrice,
        maxPrice: current.maxPrice,
        minRating: current.minRating,
        sort: current.sort,
      ));
    }
  }

  void search(String value) {
    final query = value.trim();

    emit(_copy(
      query: query,
      error: '',
      clearError: true,
    ));

    _searchDebounce?.cancel();

    _searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () {
        if (!isClosed) {
          load();
        }
      },
    );
  }

  Future<void> selectCategory(String value) async {
    if (value == state.category) return;

    emit(_copy(
      category: value,
      error: '',
      clearError: true,
    ));

    await load();
  }

  void setMinPrice(double value) {
    final safeValue = value.clamp(0.0, state.maxPrice);

    emit(_copy(minPrice: safeValue));
  }

  void setPrice(double value) {
    final safeValue = value.clamp(state.minPrice, 1000.0);

    emit(_copy(maxPrice: safeValue));
  }

  void setRating(double value) {
    emit(_copy(
      minRating: value.clamp(0.0, 5.0),
    ));
  }

  void setSort(String value) {
    const allowedSorts = [
      'default',
      'price_low',
      'price_high',
      'rating',
    ];

    if (!allowedSorts.contains(value)) return;

    emit(_copy(sort: value));
  }

  void resetFilters() {
    final categoryChanged = state.category.isNotEmpty;

    emit(_copy(
      category: '',
      minPrice: 0,
      maxPrice: 1000,
      minRating: 0,
      sort: 'default',
      error: '',
      clearError: true,
    ));

    if (categoryChanged) {
      load();
    }
  }

  ProductsState _copy({
    bool? loading,
    List<Product>? products,
    List<String>? categories,
    String? error,
    bool clearError = false,
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
    double? minRating,
    String? sort,
  }) {
    return ProductsState(
      loading: loading ?? state.loading,
      products: products ?? state.products,
      categories: categories ?? state.categories,
      error: clearError ? '' : (error ?? state.error),
      query: query ?? state.query,
      category: category ?? state.category,
      minPrice: minPrice ?? state.minPrice,
      maxPrice: maxPrice ?? state.maxPrice,
      minRating: minRating ?? state.minRating,
      sort: sort ?? state.sort,
    );
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    _requestId++;
    return super.close();
  }
}
