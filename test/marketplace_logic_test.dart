import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/models/laptop.dart';
import 'package:laptop_hub/services/laptop_filter.dart';
import 'package:laptop_hub/services/marketplace_logic.dart';

void main() {
  group('chat id', () {
    test('is deterministic for the same buyer, seller and laptop', () {
      final a = MarketplaceLogic.chatIdFor(
        laptopId: 'lap1',
        buyerId: 'buyer1',
        sellerId: 'seller1',
      );
      final b = MarketplaceLogic.chatIdFor(
        laptopId: 'lap1',
        buyerId: 'buyer1',
        sellerId: 'seller1',
      );
      expect(a, b);
      expect(a, 'lap1__buyer1__seller1');
    });

    test('differs for a different buyer or laptop', () {
      final base = MarketplaceLogic.chatIdFor(
        laptopId: 'lap1',
        buyerId: 'buyer1',
        sellerId: 'seller1',
      );
      expect(
        MarketplaceLogic.chatIdFor(
          laptopId: 'lap1',
          buyerId: 'buyer2',
          sellerId: 'seller1',
        ),
        isNot(base),
      );
      expect(
        MarketplaceLogic.chatIdFor(
          laptopId: 'lap2',
          buyerId: 'buyer1',
          sellerId: 'seller1',
        ),
        isNot(base),
      );
    });

    test('sanitizes unsafe characters', () {
      expect(
        MarketplaceLogic.chatIdFor(
          laptopId: 'a/b',
          buyerId: 'x@y.com',
          sellerId: 's 1',
        ),
        'a_b__x_y_com__s_1',
      );
    });
  });

  group('ratings', () {
    test('average of ratings', () {
      expect(MarketplaceLogic.ratingAverage([5, 4, 3]), 4.0);
      expect(MarketplaceLogic.ratingAverage([5, 5, 4]), closeTo(4.67, 0.01));
    });

    test('no reviews gives zero', () {
      expect(MarketplaceLogic.ratingAverage([]), 0);
      expect(MarketplaceLogic.ratingAverage([0, 0]), 0);
    });
  });

  group('order status', () {
    test('maps statuses to timeline steps', () {
      expect(MarketplaceLogic.orderStatusStep('Pending'), 0);
      expect(MarketplaceLogic.orderStatusStep('Placed'), 0);
      expect(MarketplaceLogic.orderStatusStep('Confirmed'), 1);
      expect(MarketplaceLogic.orderStatusStep('Shipped'), 2);
      expect(MarketplaceLogic.orderStatusStep('Delivered'), 3);
      expect(MarketplaceLogic.orderStatusStep('Cancelled'), -1);
      expect(MarketplaceLogic.orderStatusStep('whatever'), -1);
    });

    test('cancellable only before shipping', () {
      expect(MarketplaceLogic.isCancellable('Pending'), isTrue);
      expect(MarketplaceLogic.isCancellable('Confirmed'), isTrue);
      expect(MarketplaceLogic.isCancellable('Shipped'), isFalse);
      expect(MarketplaceLogic.isCancellable('Delivered'), isFalse);
      expect(MarketplaceLogic.isCancellable('Cancelled'), isFalse);
    });

    test('cancelled detection is case-insensitive', () {
      expect(MarketplaceLogic.isCancelled('cancelled'), isTrue);
      expect(MarketplaceLogic.isCancelled('Confirmed'), isFalse);
    });
  });

  group('seller phone', () {
    test('accepts Pakistani mobile numbers', () {
      expect(MarketplaceLogic.isValidPakistaniMobile('03001234567'), isTrue);
      expect(MarketplaceLogic.isValidPakistaniMobile('0300-1234567'), isTrue);
    });

    test('rejects invalid numbers', () {
      expect(MarketplaceLogic.isValidPakistaniMobile('123'), isFalse);
      expect(MarketplaceLogic.isValidPakistaniMobile('04001234567'), isFalse);
      expect(MarketplaceLogic.isValidPakistaniMobile(''), isFalse);
    });
  });

  group('city filter', () {
    Laptop make(String name, String? city) => Laptop(
      name: name,
      specs: '',
      price: 'Rs. 100,000',
      image: 'assets/images/L1.jpg',
      brand: 'Dell',
      ram: '8GB',
      storage: '256GB SSD',
      processor: 'i5',
      condition: 'Used - Good',
      category: 'Business',
      description: '',
      location: city,
    );

    test('filters by city case-insensitively', () {
      final laptops = [
        make('A', 'Lahore'),
        make('B', 'Karachi'),
        make('C', null),
      ];
      final result = LaptopFilter.apply(laptops, city: 'lahore');
      expect(result.map((l) => l.name), ['A']);
    });

    test('All keeps everything and search matches city', () {
      final laptops = [make('A', 'Lahore'), make('B', 'Karachi')];
      expect(LaptopFilter.apply(laptops).length, 2);
      expect(
        LaptopFilter.apply(laptops, searchQuery: 'karachi').map((l) => l.name),
        ['B'],
      );
    });
  });

  test('laptop key prefers id and falls back to name', () {
    expect(MarketplaceLogic.laptopKey(id: 'abc', name: 'Dell X'), 'abc');
    expect(MarketplaceLogic.laptopKey(id: '', name: 'Dell X'), 'Dell_X');
    expect(MarketplaceLogic.laptopKey(name: 'Dell X'), 'Dell_X');
  });

  group('international phone for call/WhatsApp', () {
    test('converts 03 number to 92 format', () {
      expect(
        MarketplaceLogic.toInternationalPkPhone('03001234567'),
        '923001234567',
      );
      expect(
        MarketplaceLogic.toInternationalPkPhone('0300 123-4567'),
        '923001234567',
      );
      expect(
        MarketplaceLogic.toInternationalPkPhone('+923001234567'),
        '923001234567',
      );
    });
    test('rejects invalid numbers', () {
      expect(MarketplaceLogic.toInternationalPkPhone('123'), isNull);
      expect(MarketplaceLogic.toInternationalPkPhone(''), isNull);
      expect(MarketplaceLogic.toInternationalPkPhone('02134567890'), isNull);
    });
  });

  group('notification badge', () {
    final seen = DateTime(2026, 12, 21, 12);
    test('never opened counts every order', () {
      expect(
        MarketplaceLogic.unreadNotificationCount([
          DateTime(2026, 12, 20),
          null,
          DateTime(2026, 12, 21),
        ], null),
        3,
      );
    });
    test('only orders after last seen count', () {
      expect(
        MarketplaceLogic.unreadNotificationCount([
          DateTime(2026, 12, 21, 11),
          DateTime(2026, 12, 21, 12, 30),
          null,
        ], seen),
        1,
      );
      expect(MarketplaceLogic.unreadNotificationCount([], seen), 0);
    });
    test('badge label caps at 99+', () {
      expect(MarketplaceLogic.badgeLabel(3), '3');
      expect(MarketplaceLogic.badgeLabel(99), '99');
      expect(MarketplaceLogic.badgeLabel(150), '99+');
    });
  });

  group('admin gate', () {
    test('only the admin email passes, case-insensitive', () {
      expect(MarketplaceLogic.isAdminEmail('rizwajadoon16@gmail.com'), isTrue);
      expect(MarketplaceLogic.isAdminEmail('RizwaJadoon16@Gmail.com'), isTrue);
      expect(MarketplaceLogic.isAdminEmail('someone@example.com'), isFalse);
      expect(MarketplaceLogic.isAdminEmail(null), isFalse);
      expect(MarketplaceLogic.isAdminEmail(''), isFalse);
    });
    test('contact email falls back to the admin inbox', () {
      // Seller with a real email keeps their own inbox.
      expect(
        MarketplaceLogic.contactEmailFor('seller@example.com'),
        'seller@example.com',
      );
      expect(
        MarketplaceLogic.contactEmailFor('  seller@example.com  '),
        'seller@example.com',
      );
      // Featured listings (missing/blank/non-email) reach the admin.
      expect(
        MarketplaceLogic.contactEmailFor(null),
        MarketplaceLogic.adminEmail,
      );
      expect(MarketplaceLogic.contactEmailFor(''), MarketplaceLogic.adminEmail);
      expect(
        MarketplaceLogic.contactEmailFor('Laptop Hub Seller'),
        MarketplaceLogic.adminEmail,
      );
    });
    test('order statuses cover the full lifecycle', () {
      expect(MarketplaceLogic.orderStatuses, [
        'Placed',
        'Confirmed',
        'Shipped',
        'Delivered',
        'Cancelled',
      ]);
    });
  });
}
