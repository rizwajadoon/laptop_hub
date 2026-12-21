import 'package:flutter/material.dart';

import '../models/laptop.dart';
import '../services/user_preferences.dart';

/// Shared favourite key logic so every screen (Home, Categories, detail,
/// Favourites) agrees on what "this laptop is favourited" means.
class Favourites {
  static String keyFor(Laptop laptop) =>
      (laptop.id != null && laptop.id!.isNotEmpty) ? laptop.id! : laptop.name;

  static bool isFavourite(Set<String> keys, Laptop laptop) =>
      keys.contains(keyFor(laptop)) || keys.contains(laptop.name);

  /// Toggles [laptop] in [keys] in place. Returns true when it was added.
  static bool toggle(Set<String> keys, Laptop laptop) {
    if (isFavourite(keys, laptop)) {
      keys.remove(keyFor(laptop));
      keys.remove(laptop.name);
      return false;
    }
    // Store both keys: a listing opened from My Listings may carry no
    // document id while the Favourites stream copy does (and vice versa).
    keys.add(keyFor(laptop));
    keys.add(laptop.name);
    return true;
  }

  static void showFeedback(BuildContext context, bool added) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added ? 'Added to favourites' : 'Removed from favourites',
          ),
          backgroundColor: added
              ? const Color(0xFF059669)
              : const Color(0xFF173B63),
          duration: const Duration(seconds: 2),
        ),
      );
  }
}

/// Heart button with a guaranteed 36px opaque tap target.
///
/// IMPORTANT: when placed over a card image it must come AFTER the image in
/// the Stack's children, otherwise the full-width image covers it and taps
/// never reach the heart (the original bug).
class FavouriteHeartButton extends StatelessWidget {
  final bool isFavourite;
  final VoidCallback onToggle;

  const FavouriteHeartButton({
    super.key,
    required this.isFavourite,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(color: Color(0x26000000), blurRadius: 5),
            ],
          ),
          child: Icon(
            isFavourite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: 20,
            color: isFavourite ? Colors.red : Colors.grey,
          ),
        ),
      ),
    );
  }
}

/// Self-contained favourite heart for the detail page app bar: loads the
/// persisted state, toggles + saves via [UserPreferences], and gives
/// snackbar feedback. Works for guests (no login needed).
class LaptopFavouriteButton extends StatefulWidget {
  final Laptop laptop;

  /// Compact: bare 36px heart for card rows (no app-bar padding/centering).
  final bool compact;

  const LaptopFavouriteButton({
    super.key,
    required this.laptop,
    this.compact = false,
  });

  @override
  State<LaptopFavouriteButton> createState() => _LaptopFavouriteButtonState();
}

class _LaptopFavouriteButtonState extends State<LaptopFavouriteButton> {
  Set<String> _keys = {};
  bool _loaded = false;
  late final Future<void> _loadFuture;

  bool get _isFavourite => Favourites.isFavourite(_keys, widget.laptop);

  @override
  void initState() {
    super.initState();
    _loadFuture = _load();
  }

  Future<void> _load() async {
    final keys = await UserPreferences.getFavouriteLaptops();
    if (mounted) {
      setState(() {
        _keys = keys;
        _loaded = true;
      });
    }
  }

  Future<void> _toggle() async {
    // Wait for the initial load so it cannot overwrite this toggle
    // (that made the heart stay grey on the detail page).
    if (!_loaded) await _loadFuture;
    final added = Favourites.toggle(_keys, widget.laptop);
    setState(() {});
    await UserPreferences.saveFavouriteLaptops(_keys);
    if (mounted) Favourites.showFeedback(context, added);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compact) {
      return FavouriteHeartButton(
        isFavourite: _loaded && _isFavourite,
        onToggle: _toggle,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Center(
        child: FavouriteHeartButton(
          isFavourite: _loaded && _isFavourite,
          onToggle: _toggle,
        ),
      ),
    );
  }
}
