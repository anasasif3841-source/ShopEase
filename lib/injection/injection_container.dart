
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/network/dio_client.dart';
import '../../features/products/data/products_repository_impl.dart';
import '../../features/products/domain/products_repository.dart';
import '../../features/products/presentation/bloc/products_cubit.dart';

import '../../features/cart/data/cart_repository.dart';
import '../../features/cart/presentation/cart_cubit.dart';

import '../../features/wishlist/data/wishlist_repository.dart';
import '../../features/wishlist/presentation/wishlist_cubit.dart';

import '../../features/checkout/presentation/checkout_cubit.dart';

import '../../features/orders/data/orders_repository.dart';
import '../../features/orders/presentation/orders_cubit.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Network
  if (!getIt.isRegistered<DioClient>()) {
    getIt.registerLazySingleton<DioClient>(
      () => DioClient(),
    );
  }

  // Repositories
  if (!getIt.isRegistered<ProductsRepository>()) {
    getIt.registerLazySingleton<ProductsRepository>(
      () => ProductsRepositoryImpl(getIt<DioClient>()),
    );
  }

  if (!getIt.isRegistered<CartRepository>()) {
    getIt.registerLazySingleton<CartRepository>(
      () => CartRepository(Hive.box('cart')),
    );
  }

  if (!getIt.isRegistered<WishlistRepository>()) {
    getIt.registerLazySingleton<WishlistRepository>(
      () => WishlistRepository(Hive.box('wishlist')),
    );
  }

  if (!getIt.isRegistered<OrdersRepository>()) {
    getIt.registerLazySingleton<OrdersRepository>(
      () => OrdersRepository(Hive.box('orders')),
    );
  }

  // Cubits
  if (!getIt.isRegistered<ProductsCubit>()) {
    getIt.registerFactory<ProductsCubit>(
      () => ProductsCubit(getIt<ProductsRepository>()),
    );
  }

  if (!getIt.isRegistered<CartCubit>()) {
    getIt.registerFactory<CartCubit>(
      () => CartCubit(getIt<CartRepository>()),
    );
  }

  if (!getIt.isRegistered<WishlistCubit>()) {
    getIt.registerFactory<WishlistCubit>(
      () => WishlistCubit(getIt<WishlistRepository>()),
    );
  }

  if (!getIt.isRegistered<OrdersCubit>()) {
    getIt.registerFactory<OrdersCubit>(
      () => OrdersCubit(getIt<OrdersRepository>()),
    );
  }

  if (!getIt.isRegistered<CheckoutCubit>()) {
    getIt.registerFactory<CheckoutCubit>(
      () => CheckoutCubit(getIt<OrdersRepository>()),
    );
  }
}
