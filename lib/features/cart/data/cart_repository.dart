
import 'package:hive_flutter/hive_flutter.dart';

import '../../products/domain/product.dart';

class CartRepository {
  CartRepository(this.box);

  final Box box;

  List<Map<String, dynamic>> get items {
    return box.values
        .whereType<Map>()
        .map((value) {
          try {
            return Map<String, dynamic>.from(value);
          } catch (_) {
            return <String, dynamic>{};
          }
        })
        .where((item) => item.isNotEmpty)
        .toList();
  }

  double get total {
    return items.fold<double>(0.0, (sum, item) {
      final price = (item['price'] as num?)?.toDouble();
      final quantity = (item['quantity'] as num?)?.toInt();

      if (price == null ||
          quantity == null ||
          !price.isFinite ||
          price < 0 ||
          quantity <= 0) {
        return sum;
      }

      final itemTotal = price * quantity;

      if (!itemTotal.isFinite) return sum;

      return sum + itemTotal;
    });
  }

  int get count {
    return items.fold<int>(0, (sum, item) {
      final quantity = (item['quantity'] as num?)?.toInt() ?? 0;

      if (quantity <= 0) return sum;

      return sum + quantity;
    });
  }

  Future<void> add(Product product) async {
    if (product.id <= 0 ||
        !product.price.isFinite ||
        product.price < 0) {
      throw ArgumentError('Invalid product information.');
    }

    final key = product.id.toString();
    final old = box.get(key);

    if (old == null) {
      await box.put(key, {
        ...product.toMap(),
        'quantity': 1,
      });
      return;
    }

    if (old is! Map) {
      throw StateError('Invalid cart item data.');
    }

    final map = Map<String, dynamic>.from(old);

    final oldQuantity =
        (map['quantity'] as num?)?.toInt() ?? 0;

    if (oldQuantity < 0 || oldQuantity >= 999) {
      throw StateError('Maximum product quantity reached.');
    }

    map['quantity'] = oldQuantity + 1;

    await box.put(key, map);
  }

  Future<void> quantity(int id, int value) async {
    if (id <= 0) return;

    final key = id.toString();

    if (value <= 0) {
      await box.delete(key);
      return;
    }

    if (value > 999) {
      throw ArgumentError('Maximum quantity is 999.');
    }

    final old = box.get(key);

    if (old is Map) {
      final map = Map<String, dynamic>.from(old);
      map['quantity'] = value;

      await box.put(key, map);
    }
  }

  Future<void> remove(int id) async {
    if (id <= 0) return;

    await box.delete(id.toString());
  }

  Future<void> clear() async {
    await box.clear();
  }
}
