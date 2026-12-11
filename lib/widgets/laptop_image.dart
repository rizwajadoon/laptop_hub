import 'package:flutter/material.dart';
import 'dart:typed_data';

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
    } else if (imageBytes != null) {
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
    } else {
      return Image.asset(
        imagePath,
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
}
