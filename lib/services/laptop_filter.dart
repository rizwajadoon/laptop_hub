import '../models/laptop.dart';

/// Pure search / category / price / condition filtering + sorting for the
/// Home screen, extracted so it can be unit-tested without Firestore.
class LaptopFilter {
  static int priceValue(String price) =>
      int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  static List<Laptop> apply(
    List<Laptop> allLaptops, {
    String searchQuery = '',
    String category = 'All',
    String sortOption = 'Recommended',
    int? minPrice,
    int? maxPrice,
    String condition = 'All',
    String city = 'All',
  }) {
    final query = searchQuery.trim().toLowerCase();

    final filtered = allLaptops.where((laptop) {
      bool matchesCategory = true;
      if (category == 'Flash Sale') {
        matchesCategory = laptop.isFlash;
      } else if (category != 'All') {
        matchesCategory = laptop.category == category;
      }

      bool matchesSearch = true;
      if (query.isNotEmpty) {
        matchesSearch =
            laptop.name.toLowerCase().contains(query) ||
            laptop.brand.toLowerCase().contains(query) ||
            laptop.specs.toLowerCase().contains(query) ||
            laptop.processor.toLowerCase().contains(query) ||
            (laptop.location ?? '').toLowerCase().contains(query);
      }

      final price = priceValue(laptop.price);
      final matchesPrice =
          (minPrice == null || price >= minPrice) &&
          (maxPrice == null || price <= maxPrice);

      final matchesCondition =
          condition == 'All' ||
          laptop.condition.trim().toLowerCase() ==
              condition.trim().toLowerCase();

      final matchesCity =
          city == 'All' ||
          (laptop.location ?? '').trim().toLowerCase() ==
              city.trim().toLowerCase();

      return matchesCategory &&
          matchesSearch &&
          matchesPrice &&
          matchesCondition &&
          matchesCity;
    }).toList();

    filtered.sort((a, b) {
      switch (sortOption) {
        case 'Price: Low to High':
          return priceValue(a.price).compareTo(priceValue(b.price));
        case 'Price: High to Low':
          return priceValue(b.price).compareTo(priceValue(a.price));
        case 'Name A-Z':
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        default:
          return 0;
      }
    });

    return filtered;
  }
}
