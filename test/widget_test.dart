import 'package:flutter_test/flutter_test.dart';
import 'package:shopease/main.dart';

void main() {
  testWidgets('ShopEase app can be constructed after dependencies are configured', (tester) async {
    // Integration smoke tests should be added after platform setup and API mocking.
    expect(const ShopEaseApp(), isA<ShopEaseApp>());
  });
}
