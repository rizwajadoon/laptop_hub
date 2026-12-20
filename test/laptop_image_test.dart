import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_hub/widgets/laptop_image.dart';

void main() {
  group('normalizeLaptopImagePath', () {
    test('keeps correct asset path', () {
      expect(
        normalizeLaptopImagePath('assets/images/L6.jpg'),
        'assets/images/L6.jpg',
      );
    });

    test('fixes stored variants', () {
      expect(normalizeLaptopImagePath('images/L6.jpg'), 'assets/images/L6.jpg');
      expect(
        normalizeLaptopImagePath('/assets/images/L6.jpg'),
        'assets/images/L6.jpg',
      );
      expect(
        normalizeLaptopImagePath(r'assets\images\L6.jpg'),
        'assets/images/L6.jpg',
      );
      expect(normalizeLaptopImagePath('  L6.jpg '), 'assets/images/L6.jpg');
      expect(normalizeLaptopImagePath(''), 'assets/images/L1.jpg');
    });

    test('leaves network and data URLs unchanged', () {
      expect(
        normalizeLaptopImagePath('https://example.com/a.jpg'),
        'https://example.com/a.jpg',
      );
      expect(
        normalizeLaptopImagePath('data:image/png;base64,abc'),
        'data:image/png;base64,abc',
      );
    });
  });

  test('all 14 seed image assets exist and are valid images', () {
    final dir = Directory('assets/images');
    final files = dir.listSync().whereType<File>().toList();
    expect(files.length, 14);
    for (final file in files) {
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(1000), reason: file.path);
      final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8;
      final isWebp =
          String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
          String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP';
      expect(isJpeg || isWebp, isTrue, reason: '${file.path} not an image');
    }
  });

  testWidgets('renders an Image for full and short asset paths', (
    tester,
  ) async {
    for (final path in ['assets/images/L6.jpg', 'images/L6.jpg']) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LaptopImageWidget(
              imagePath: path,
              width: 200,
              height: 140,
              label: 'ASUS',
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(Image), findsOneWidget, reason: path);
      final image = tester.widget<Image>(find.byType(Image));
      // cacheWidth wraps the provider in a ResizeImage.
      final provider = image.image is ResizeImage
          ? (image.image as ResizeImage).imageProvider
          : image.image;
      expect((provider as AssetImage).assetName, 'assets/images/L6.jpg');
    }
  });
}
