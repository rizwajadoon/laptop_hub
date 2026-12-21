import 'package:flutter/material.dart';

import '../models/laptop.dart';
import 'laptop_image.dart';

/// Small badge chip (FLASH / M3 Pro / RTX / OLED ...). Text ellipsizes
/// instead of overflowing on narrow phone cards.
class LaptopBadgeChip extends StatelessWidget {
  final String label;
  final bool isFlash;

  const LaptopBadgeChip({super.key, required this.label, this.isFlash = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        gradient: isFlash
            ? const LinearGradient(
                colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
              )
            : null,
        color: isFlash ? null : const Color(0xFF0D1B2A),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isFlash) ...[
            const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.white,
              size: 10,
            ),
            const SizedBox(width: 2),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 84),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isFlash ? Colors.white : const Color(0xFF00E5FF),
                fontSize: 8.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card top area shared by Home / Categories / My Listings grid cards.
///
/// Layout (no overlays, so nothing is covered or clipped on phones):
///   [FLASH] [badge] ............ [heart]   <- fixed-height row ABOVE image
///   [        image, BoxFit.cover        ]  <- rounded corners, fixed height
class LaptopCardTop extends StatelessWidget {
  final Laptop laptop;

  /// Favourite heart button shown at the right of the badge row.
  final Widget heart;
  final double imageHeight;

  const LaptopCardTop({
    super.key,
    required this.laptop,
    required this.heart,
    this.imageHeight = 94,
  });

  @override
  Widget build(BuildContext context) {
    final hasBadge = laptop.badge != null && laptop.badge!.trim().isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Badge + heart row above the image. Fixed height keeps every
        // card in the grid aligned whether or not it has badges.
        SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 4, 0),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      if (laptop.isFlash)
                        const LaptopBadgeChip(label: 'FLASH', isFlash: true),
                      if (hasBadge) LaptopBadgeChip(label: laptop.badge!),
                    ],
                  ),
                ),
                heart,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: imageHeight,
              width: double.infinity,
              child: LaptopImageWidget(
                imagePath: laptop.image,
                imageBytes: laptop.imageBytes,
                fit: BoxFit.cover,
                width: double.infinity,
                height: imageHeight,
                label: laptop.brand,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
