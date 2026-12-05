
import 'package:hive_flutter/hive_flutter.dart';

import '../../products/domain/product.dart';

class WishlistRepository {
  WishlistRepository(this.box);

  final Box box;

  List<Product> get products {
    return box.values
        .whereType<Map>()
        .map((value) {
          return Product.fromJson(
            Map<String, dynamic>.from(value),
          );
        })
        .toList();
  }

  bool contains(int id) {
    return box.containsKey(id.toString());
  }

  Future<void> toggle(Product product) async {
    final key = product.id.toString();

    if (box.containsKey(key)) {
      await box.delete(key);
    } else {
      await box.put(key, product.toMap());
    }
  }

  Future<void> remove(int id) async {
    await box.delete(id.toString());
  }

  Future<void> clear() async {
    await box.clear();
  }
}
