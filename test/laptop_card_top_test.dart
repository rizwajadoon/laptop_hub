import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/models/laptop.dart';
import 'package:laptop_hub/widgets/favourite_heart_button.dart';
import 'package:laptop_hub/widgets/laptop_card_top.dart';
import 'package:laptop_hub/widgets/laptop_image.dart';

Laptop _laptop({String? badge, bool isFlash = false}) => Laptop(
  name: 'MacBook Pro 14',
  specs: 'M3 Pro • 18GB • 512GB',
  price: 'Rs. 450,000',
  image: 'assets/images/L1.jpg',
  brand: 'Apple',
  ram: '18GB',
  storage: '512GB',
  processor: 'M3 Pro',
  condition: 'Used - Like New',
  category: 'Premium',
  isFlash: isFlash,
  badge: badge,
  description: 'Test listing',
);

void main() {
  testWidgets(
    'phone 360 width: badges and heart sit above image, nothing clipped',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Two grid columns like Home on a 360px phone.
                  Expanded(
                    child: LaptopCardTop(
                      laptop: _laptop(badge: 'M3 Pro', isFlash: true),
                      heart: FavouriteHeartButton(
                        isFavourite: false,
                        onToggle: () {},
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LaptopCardTop(
                      laptop: _laptop(badge: 'RTX 4070 OLED'),
                      heart: FavouriteHeartButton(
                        isFavourite: true,
                        onToggle: () {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('FLASH'), findsOneWidget);
      expect(find.text('M3 Pro'), findsOneWidget);
      expect(find.text('RTX 4070 OLED'), findsOneWidget);

      final badgeRect = tester.getRect(find.text('M3 Pro'));
      final heartRect = tester.getRect(find.byType(FavouriteHeartButton).first);
      final imageRect = tester.getRect(find.byType(LaptopImageWidget).first);

      // Badge row and heart are fully above the image: no overlap/clipping.
      expect(badgeRect.bottom, lessThanOrEqualTo(imageRect.top));
      expect(heartRect.bottom, lessThanOrEqualTo(imageRect.top));
      // Everything inside the 360px phone width.
      expect(imageRect.right, lessThanOrEqualTo(360));
      expect(heartRect.right, lessThanOrEqualTo(360));
      // Image fills its area at the consistent height.
      expect(imageRect.height, 94);
    },
  );
}
