import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/models/laptop.dart';

void main() {
  group('Laptop Model Unit Tests', () {
    test('toMap and fromMap should correctly serialize and deserialize a Laptop object with userId', () {
      const laptop = Laptop(
        id: 'doc_123',
        userId: 'user_abc_789',
        name: 'Test MacBook',
        specs: '16GB RAM | 512GB SSD',
        originalPrice: 'Rs. 200,000',
        price: 'Rs. 180,000',
        image: 'https://example.com/laptop.jpg',
        brand: 'Apple',
        ram: '16GB',
        storage: '512GB SSD',
        processor: 'Apple M2',
        condition: 'Used - Excellent',
        category: 'MacBooks',
        isFlash: true,
        badge: 'M2 Chip',
        description: 'Test description for laptop',
      );

      final map = laptop.toMap();

      expect(map['id'], 'doc_123');
      expect(map['userId'], 'user_abc_789');
      expect(map['name'], 'Test MacBook');
      expect(map['brand'], 'Apple');
      expect(map['price'], 'Rs. 180,000');
      expect(map['isFlash'], true);
      expect(map['category'], 'MacBooks');

      final deserializedLaptop = Laptop.fromMap(map, id: 'doc_123');

      expect(deserializedLaptop.id, 'doc_123');
      expect(deserializedLaptop.userId, 'user_abc_789');
      expect(deserializedLaptop.name, 'Test MacBook');
      expect(deserializedLaptop.brand, 'Apple');
      expect(deserializedLaptop.price, 'Rs. 180,000');
      expect(deserializedLaptop.isFlash, true);
      expect(deserializedLaptop.category, 'MacBooks');
      expect(deserializedLaptop.description, 'Test description for laptop');
    });

    test('copyWith should update specified fields including userId while maintaining unchanged fields', () {
      const laptop = Laptop(
        id: '1',
        userId: 'user_111',
        name: 'Dell XPS 13',
        specs: '8GB | 256GB',
        price: 'Rs. 90,000',
        image: 'assets/images/L2.jpg',
        brand: 'Dell',
        ram: '8GB',
        storage: '256GB',
        processor: 'i5',
        condition: 'Good',
        category: 'Business',
        description: 'Original description',
      );

      final updatedLaptop = laptop.copyWith(
        userId: 'user_222',
        price: 'Rs. 85,000',
        ram: '16GB',
        specs: '16GB | 256GB',
      );

      expect(updatedLaptop.id, '1');
      expect(updatedLaptop.userId, 'user_222');
      expect(updatedLaptop.name, 'Dell XPS 13');
      expect(updatedLaptop.price, 'Rs. 85,000');
      expect(updatedLaptop.ram, '16GB');
      expect(updatedLaptop.specs, '16GB | 256GB');
      expect(updatedLaptop.brand, 'Dell');
    });

    test('fromMap should handle missing userId gracefully as null', () {
      final legacyMap = {
        'name': 'Seed Laptop',
        'price': 'Rs. 100,000',
      };

      final laptop = Laptop.fromMap(legacyMap);
      expect(laptop.userId, isNull);
      expect(laptop.name, 'Seed Laptop');
    });
  });
}
