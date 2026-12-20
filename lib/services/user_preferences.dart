import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserPhone = 'user_phone';
  static const String _keyUserLocation = 'user_location';
  static const String _keyLastCategory = 'last_category';
  static const String _keyUserProfileImage = 'user_profile_image';
  static const String _keyFavouriteLaptops = 'favourite_laptops';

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
}
