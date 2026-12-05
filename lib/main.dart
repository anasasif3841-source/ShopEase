import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/cart/presentation/cart_cubit.dart';
import 'features/wishlist/presentation/wishlist_cubit.dart';
import 'injection/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('cart');
  await Hive.openBox('wishlist');
  await Hive.openBox('addresses');
  await Hive.openBox('orders');
  await configureDependencies();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<CartCubit>(create: (_) => getIt<CartCubit>()),
        BlocProvider<WishlistCubit>(create: (_) => getIt<WishlistCubit>()),
      ],
      child: const ShopEaseApp(),
    ),
  );
}

class ShopEaseApp extends StatelessWidget {
  const ShopEaseApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'ShopEase',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: appRouter,
      );
}
