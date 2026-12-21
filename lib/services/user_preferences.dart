import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserLocation = 'user_location';
  static const String _keyLastCategory = 'last_category';
  static const String _keyUserProfileImage = 'user_profile_image';
  static const String _keyFavouriteLaptops = 'favourite_laptops';
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyRecentlyViewed = 'recently_viewed_laptops';
  static const String _keyNotificationsLastSeen = 'notifications_last_seen_';
  static const String _keyCartLaptops = 'cart_laptops';

  static Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
  }

  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName) ?? 'Jane Doe';
  }

  static Future<void> saveUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserEmail, email);
  }

  static Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail) ?? 'janedoe@example.com';
  }

  static Future<void> saveUserPhone(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserPhone, phone);
  }

  static Future<String> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserPhone) ?? '+92 300 1234567';
  }

  static Future<void> saveUserLocation(String location) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserLocation, location);
  }

  static Future<String> getUserLocation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserLocation) ?? 'Lahore, Pakistan';
  }

  static Future<void> saveLastCategory(String category) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastCategory, category);
  }

  static Future<String> getLastCategory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastCategory) ?? 'All';
  }

  static Future<void> saveUserProfileImage(String base64Image) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserProfileImage, base64Image);
  }

  static Future<String?> getUserProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserProfileImage);
  }

  /// Favourite laptop keys (document id when available, otherwise name),
  /// persisted so hearts survive app restarts.
  static Future<Set<String>> getFavouriteLaptops() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_keyFavouriteLaptops) ?? const []).toSet();
  }

  static Future<void> saveFavouriteLaptops(Set<String> favourites) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyFavouriteLaptops, favourites.toList());
  }

  /// Dark mode on/off, applied app-wide via MaterialApp.themeMode.
  static Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  static Future<void> saveDarkMode(bool dark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, dark);
  }

  /// Recently viewed laptop keys (document id when available, otherwise
  /// name), most recent first, capped at 10.
  static Future<List<String>> getRecentlyViewed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyRecentlyViewed) ?? const [];
  }

  static Future<void> addRecentlyViewed(String key) async {
    if (key.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final recent = prefs.getStringList(_keyRecentlyViewed) ?? <String>[];
    recent.remove(key);
    recent.insert(0, key);
    await prefs.setStringList(_keyRecentlyViewed, recent.take(10).toList());
  }

  /// When this user last opened Notifications (per account), used for the
  /// bell badge unread count. Null means never opened.
  static Future<DateTime?> getNotificationsLastSeen(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final millis = prefs.getInt('$_keyNotificationsLastSeen$uid');
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  static Future<void> saveNotificationsLastSeen(
    String uid,
    DateTime when,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      '$_keyNotificationsLastSeen$uid',
      when.millisecondsSinceEpoch,
    );
  }

  /// Cart laptop keys (document id when available, otherwise name).
  static Future<List<String>> getCartLaptops() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyCartLaptops) ?? const [];
  }

  static Future<void> saveCartLaptops(List<String> keys) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyCartLaptops, keys);
  }
}
