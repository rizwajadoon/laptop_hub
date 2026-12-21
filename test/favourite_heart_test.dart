import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/models/laptop.dart';
import 'package:laptop_hub/services/user_preferences.dart';
import 'package:laptop_hub/widgets/favourite_heart_button.dart';
import 'package:laptop_hub/widgets/laptop_image.dart';
import 'package:shared_preferences/shared_preferences.dart';

Laptop _laptop({String? id = 'doc1'}) => Laptop(
  id: id,
  name: 'Acer Aspire 5',
  specs: '8GB RAM | 512GB SSD',
  price: 'Rs. 78,000',
  image: 'assets/images/L6.jpg',
  brand: 'Acer',
  ram: '8GB',
  storage: '512GB',
  processor: 'Ryzen 5',
  condition: 'Used - Good',
  category: 'Business',
  description: 'Test laptop',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Favourites logic', () {
    test('toggle adds by id, then removes', () {
      final keys = <String>{};
      final laptop = _laptop();
      expect(Favourites.isFavourite(keys, laptop), isFalse);
      expect(Favourites.toggle(keys, laptop), isTrue);
      expect(keys, {'doc1', 'Acer Aspire 5'});
      expect(Favourites.isFavourite(keys, laptop), isTrue);
      expect(Favourites.toggle(keys, laptop), isFalse);
      expect(keys, isEmpty);
    });

    test('own listing favourited without id matches stream copy with id', () {
      final keys = <String>{};
      // Copy opened from My Listings may have no document id.
      expect(Favourites.toggle(keys, _laptop(id: null)), isTrue);
      // Favourites stream copy carries the id: must still match.
      expect(Favourites.isFavourite(keys, _laptop()), isTrue);
      expect(Favourites.toggle(keys, _laptop()), isFalse);
      expect(keys, isEmpty);
    });

    test('name-keyed favourite is recognised and cleared', () {
      final keys = {'Acer Aspire 5'};
      expect(Favourites.isFavourite(keys, _laptop()), isTrue);
      expect(Favourites.toggle(keys, _laptop()), isFalse);
      expect(keys, isEmpty);
    });
  });

  testWidgets('heart above the card image is tappable and fills red', (
    tester,
  ) async {
    var favourite = false;
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Center(
              child: SizedBox(
                width: 200,
                height: 132,
                child: Stack(
                  children: [
                    // Full-width image first, exactly like the Home grid card.
                    Center(
                      child: LaptopImageWidget(
                        imagePath: 'assets/images/L6.jpg',
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: 120,
                        label: 'Acer',
                      ),
                    ),
                    // Heart LAST so it sits on top of the image.
                    Positioned(
                      top: 4,
                      right: 6,
                      child: FavouriteHeartButton(
                        isFavourite: favourite,
                        onToggle: () => setState(() {
                          favourite = !favourite;
                          taps++;
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    final heartSize = tester.getSize(find.byType(FavouriteHeartButton));
    expect(heartSize.width, greaterThanOrEqualTo(36));
    expect(heartSize.height, greaterThanOrEqualTo(36));

    await tester.tap(find.byType(FavouriteHeartButton));
    await tester.pump();
    expect(taps, 1);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    final icon = tester.widget<Icon>(find.byIcon(Icons.favorite_rounded));
    expect(icon.color, Colors.red);

    await tester.tap(find.byType(FavouriteHeartButton));
    await tester.pump();
    expect(taps, 2);
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
  });

  testWidgets('detail favourite button persists and shows feedback', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            title: const Text('Acer Aspire 5'),
            actions: [LaptopFavouriteButton(laptop: _laptop())],
          ),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

    await tester.tap(find.byType(LaptopFavouriteButton));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.text('Added to favourites'), findsOneWidget);
    expect(await UserPreferences.getFavouriteLaptops(), {
      'doc1',
      'Acer Aspire 5',
    });

    await tester.tap(find.byType(LaptopFavouriteButton));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    expect(find.text('Removed from favourites'), findsOneWidget);
    expect(await UserPreferences.getFavouriteLaptops(), isEmpty);
  });
}
