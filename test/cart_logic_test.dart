import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/models/laptop.dart';
import 'package:laptop_hub/services/cart_service.dart';

Laptop laptop(String name, String price, {String? id}) => Laptop(
  id: id,
  name: name,
  specs: '8GB RAM',
  price: price,
  image: 'assets/images/L1.jpg',
  brand: 'Dell',
  ram: '8GB',
  storage: '256GB SSD',
  processor: 'Intel Core i5',
  condition: 'Used - Good',
  category: 'Business',
  description: 'Test laptop',
);

void main() {
  group('cart logic', () {
    test('add dedupes one-of-one laptops', () {
      var keys = CartLogic.add(const [], 'a');
      keys = CartLogic.add(keys, 'b');
      keys = CartLogic.add(keys, 'a');
      expect(keys, ['a', 'b']);
    });

    test('remove only the chosen laptop', () {
      expect(CartLogic.remove(['a', 'b', 'c'], 'b'), ['a', 'c']);
      expect(CartLogic.remove(['a'], 'missing'), ['a']);
    });

    test('key prefers document id, falls back to name', () {
      expect(CartLogic.keyFor(laptop('Dell', 'Rs. 1', id: 'doc1')), 'doc1');
      expect(CartLogic.keyFor(laptop('Dell', 'Rs. 1')), 'Dell');
    });

    test('price parsing and subtotal', () {
      expect(CartLogic.parsePrice('Rs. 145,000'), 145000);
      expect(CartLogic.parsePrice('98000'), 98000);
      expect(CartLogic.parsePrice('Free'), 0);
      final items = [laptop('A', 'Rs. 78,000'), laptop('B', 'Rs. 215,000')];
      expect(CartLogic.subtotal(items), 293000);
      expect(CartLogic.formatRs(293000), 'Rs. 293,000');
      expect(CartLogic.formatRs(98000), 'Rs. 98,000');
    });
  });
}
