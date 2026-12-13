import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class LaptopImageWidget extends StatelessWidget {
  final String imagePath;
  final Uint8List? imageBytes;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double iconSize;

  const LaptopImageWidget({
    super.key,
    required this.imagePath,
    this.imageBytes,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    // 1. In-memory bytes take highest priority (e.g. freshly picked image)
    if (imageBytes != null && imageBytes!.isNotEmpty) {
      return Image.memory(
        imageBytes!,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.laptop_mac_rounded,
            size: iconSize,
            color: const Color(0xFF173B63),
          );
        },
      );
    }

    // 2. Base64 Data URL (fallback when Firebase Storage is offline/disabled)
    if (imagePath.startsWith('data:image')) {
      try {
        final base64Str = imagePath.contains(',')
            ? imagePath.split(',').last
            : imagePath;
        final bytes = base64Decode(base64Str);
        return Image.memory(
          bytes,
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.laptop_mac_rounded,
              size: iconSize,
              color: const Color(0xFF173B63),
            );
          },
        );
      } catch (e) {
        debugPrint('Error decoding base64 image: $e');
      }
    }

    // 3. Network URL (Firebase Storage download URL)
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return Image.network(
        imagePath,
        fit: fit,
        width: width,
        height: height,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: const Color(0xFF173B63),
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.laptop_mac_rounded,
            size: iconSize,
            color: const Color(0xFF173B63),
          );
        },
      );
    }

    // 4. Fallback local Asset image
    return Image.asset(
      imagePath.isNotEmpty ? imagePath : 'assets/images/L1.jpg',
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.laptop_mac_rounded,
          size: iconSize,
          color: const Color(0xFF173B63),
        );
      },
    );
  }
}
