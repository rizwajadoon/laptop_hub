import 'package:flutter/foundation.dart';

import '../models/laptop.dart';
import 'user_preferences.dart';

/// Pure cart logic, unit-tested without storage or Firestore.
/// Cart stores laptop keys (document id when available, else name);
/// each used laptop is one-of-one, so no quantities — adding twice is a
/// no-op.
class CartLogic {
  static String keyFor(Laptop laptop) =>
      (laptop.id != null && laptop.id!.trim().isNotEmpty)
      ? laptop.id!.trim()
      : laptop.name.trim();

  static List<String> add(List<String> keys, String key) =>
      keys.contains(key) ? keys : [...keys, key];

  static List<String> remove(List<String> keys, String key) =>
      keys.where((k) => k != key).toList();

  /// "Rs. 145,000" -> 145000. Unparseable prices count as 0.
  static int parsePrice(String price) =>
      int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  static int subtotal(Iterable<Laptop> laptops) =>
      laptops.fold(0, (sum, l) => sum + parsePrice(l.price));

  static String formatRs(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return 'Rs. $buffer';
  }
}

/// App-wide cart state persisted in SharedPreferences so the Home badge,
/// detail button and Cart screen always agree, guest included.
class CartStore {
  static final ValueNotifier<List<String>> keys = ValueNotifier(const []);
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    keys.value = await UserPreferences.getCartLaptops();
    _loaded = true;
  }

  static bool contains(Laptop laptop) =>
      keys.value.contains(CartLogic.keyFor(laptop));

  /// Returns true when the laptop was newly added.
  static Future<bool> add(Laptop laptop) async {
    await load();
    final next = CartLogic.add(keys.value, CartLogic.keyFor(laptop));
    if (next.length == keys.value.length) return false;
    keys.value = next;
    await UserPreferences.saveCartLaptops(next);
    return true;
  }

  static Future<void> remove(String key) async {
    await load();
    keys.value = CartLogic.remove(keys.value, key);
    await UserPreferences.saveCartLaptops(keys.value);
  }

  static Future<void> clear() async {
    keys.value = const [];
    _loaded = true;
    await UserPreferences.saveCartLaptops(const []);
  }
}
