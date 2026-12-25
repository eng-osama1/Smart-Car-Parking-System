import 'package:shared_preferences/shared_preferences.dart';

class UserIdStore {
  static const _key = 'current_user_id';

  /// Save the user ID locally (call after linking)
  static Future<void> save(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, userId);
  }

  /// Load the saved user ID, or null if the device is not linked yet
  static Future<String?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  /// Remove the saved user ID (e.g., for unlinking)
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
