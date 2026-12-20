import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Normalizes an image reference coming from Firestore / seed data so asset
/// paths always resolve, whatever variant was stored:
/// `images/L6.jpg`, `/assets/images/L6.jpg`, `assets\images\L6.jpg`,
/// ` L6.jpg ` all become `assets/images/L6.jpg`.
/// Network URLs and data URLs are returned unchanged (trimmed).
String normalizeLaptopImagePath(String raw) {
  var path = raw.trim().replaceAll('\\', '/');
  if (path.isEmpty) return 'assets/images/L1.jpg';
  if (path.startsWith('data:image') ||
      path.startsWith('http://') ||
      path.startsWith('https://')) {
    return path;
  }
  while (path.startsWith('/')) {
    path = path.substring(1);
  }
  if (path.startsWith('assets/')) return path;
  if (path.startsWith('images/')) return 'assets/$path';
  // Bare file name such as "L6.jpg".
  return 'assets/images/$path';
}

class LaptopImageWidget extends StatelessWidget {
  final String imagePath;
  final Uint8List? imageBytes;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double iconSize;

  /// Optional brand/name shown on the loading/error placeholder so a card
  /// never looks blank while its picture loads.
  final String? label;

  const LaptopImageWidget({
    super.key,
    required this.imagePath,
    this.imageBytes,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
    this.iconSize = 40,
    this.label,
  });

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF173B63), Color(0xFF14B8A6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.laptop_mac_rounded,
              size: iconSize,
              color: Colors.white.withValues(alpha: 0.9),
            ),
            if (label != null && label!.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label!.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Fade the picture in over the branded placeholder; while it is still
  /// loading (slow tunnel/hosting) the placeholder shows instead of blank.
  Widget _frameBuilder(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    if (wasSynchronouslyLoaded || frame != null) {
      return AnimatedOpacity(
        opacity: 1,
        duration: const Duration(milliseconds: 350),
        child: child,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        _placeholder(),
        const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _errorBuilder(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return _placeholder();
  }

  @override
  Widget build(BuildContext context) {
    final path = normalizeLaptopImagePath(imagePath);
    const cacheWidth = 800;

    // 1. In-memory bytes take highest priority (e.g. freshly picked image)
    if (imageBytes != null && imageBytes!.isNotEmpty) {
      return Image.memory(
        imageBytes!,
        fit: fit,
        width: width,
        height: height,
        cacheWidth: cacheWidth,
        frameBuilder: _frameBuilder,
        errorBuilder: _errorBuilder,
      );
    }

    // 2. Base64 Data URL (fallback when Firebase Storage is offline/disabled)
    if (path.startsWith('data:image')) {
      try {
        final base64Str = path.contains(',') ? path.split(',').last : path;
        final bytes = base64Decode(base64Str);
        return Image.memory(
          bytes,
          fit: fit,
          width: width,
          height: height,
          cacheWidth: cacheWidth,
          frameBuilder: _frameBuilder,
          errorBuilder: _errorBuilder,
        );
      } catch (e) {
        debugPrint('Error decoding base64 image: $e');
        return _placeholder();
      }
    }

    // 3. Network URL (Firebase Storage download URL)
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: fit,
        width: width,
        height: height,
        cacheWidth: cacheWidth,
        frameBuilder: _frameBuilder,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _placeholder();
        },
        errorBuilder: _errorBuilder,
      );
    }

    // 4. Local asset image (seed / featured listings)
    return Image.asset(
      path,
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      frameBuilder: _frameBuilder,
      errorBuilder: _errorBuilder,
    );
  }
}
