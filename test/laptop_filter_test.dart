import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/models/laptop.dart';
import 'package:laptop_hub/services/laptop_filter.dart';

Laptop laptop({
  required String name,
  String brand = '',
  String specs = '',
  String processor = '',
  String price = 'Rs. 50,000',
  String condition = 'Used',
  String category = 'Business',
  bool isFlash = false,
}) {
  return Laptop(
    name: name,
    specs: specs,
    price: price,
    image: 'assets/images/L1.jpg',
    brand: brand,
    ram: '8GB',
    storage: '256GB',
    processor: processor,
    condition: condition,
    category: category,
    isFlash: isFlash,
    description: '',
  );
}

void main() {
  final laptops = [
    laptop(
      name: 'HP EliteBook 840',
      brand: 'HP',
      specs: '16GB RAM | 512GB SSD',
      processor: 'Intel Core i7',
      price: 'Rs. 95,000',
      condition: 'Refurbished',
    ),
    laptop(
      name: 'Apple MacBook Air M1',
      brand: 'Apple',
      specs: '8GB RAM | 256GB SSD',
      processor: 'Apple M1',
      price: 'Rs. 185,000',
      condition: 'Used',
      category: 'MacBooks',
    ),
    laptop(
      name: 'Dell G15 Gaming',
      brand: 'Dell',
      specs: '16GB RAM | RTX 3050',
      processor: 'Intel Core i5',
      price: 'Rs. 210,000',
      condition: 'New',
      category: 'Gaming Laptops',
      isFlash: true,
    ),
  ];

  group('LaptopFilter search', () {
    test('empty search returns everything', () {
      expect(LaptopFilter.apply(laptops).length, 3);
      expect(LaptopFilter.apply(laptops, searchQuery: '  ').length, 3);
    });

    test('search matches name case-insensitively', () {
      final result = LaptopFilter.apply(laptops, searchQuery: 'macbook');
      expect(result.map((l) => l.name), ['Apple MacBook Air M1']);
    });

    test('search matches brand, specs and processor', () {
      expect(
        LaptopFilter.apply(laptops, searchQuery: 'dell').single.name,
        'Dell G15 Gaming',
      );
      expect(
        LaptopFilter.apply(laptops, searchQuery: 'RTX').single.name,
        'Dell G15 Gaming',
      );
      expect(
        LaptopFilter.apply(laptops, searchQuery: 'i7').single.name,
        'HP EliteBook 840',
      );
      expect(
        LaptopFilter.apply(laptops, searchQuery: 'M1').single.name,
        'Apple MacBook Air M1',
      );
    });

    test('search with no match returns empty', () {
      expect(LaptopFilter.apply(laptops, searchQuery: 'lenovo'), isEmpty);
    });
  });

  group('LaptopFilter filters and sort', () {
    test('category and flash sale filters', () {
      expect(
        LaptopFilter.apply(laptops, category: 'MacBooks').single.name,
        'Apple MacBook Air M1',
      );
      expect(
        LaptopFilter.apply(laptops, category: 'Flash Sale').single.name,
        'Dell G15 Gaming',
      );
    });

    test('price range filter', () {
      final result = LaptopFilter.apply(
        laptops,
        minPrice: 90000,
        maxPrice: 200000,
      );
      expect(result.map((l) => l.name), [
        'HP EliteBook 840',
        'Apple MacBook Air M1',
      ]);
      expect(LaptopFilter.apply(laptops, maxPrice: 50000), isEmpty);
    });

    test('condition filter is case-insensitive', () {
      expect(
        LaptopFilter.apply(laptops, condition: 'refurbished').single.name,
        'HP EliteBook 840',
      );
    });

    test('search combines with price and condition', () {
      final result = LaptopFilter.apply(
        laptops,
        searchQuery: '16GB',
        maxPrice: 100000,
        condition: 'Refurbished',
      );
      expect(result.single.name, 'HP EliteBook 840');
    });

    test('sort by price and name', () {
      expect(
        LaptopFilter.apply(
          laptops,
          sortOption: 'Price: Low to High',
        ).map((l) => l.name),
        ['HP EliteBook 840', 'Apple MacBook Air M1', 'Dell G15 Gaming'],
      );
      expect(
        LaptopFilter.apply(
          laptops,
          sortOption: 'Price: High to Low',
        ).first.name,
        'Dell G15 Gaming',
      );
      expect(
        LaptopFilter.apply(laptops, sortOption: 'Name A-Z').first.name,
        'Apple MacBook Air M1',
      );
    });
  });
}
