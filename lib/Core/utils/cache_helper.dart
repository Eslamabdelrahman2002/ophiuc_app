// Example (your actual implementation might vary, but verify keys and async nature)
import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static SharedPreferences? _preferences;

  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static Future<bool> saveData({required String key, required dynamic value}) async {
    if (_preferences == null) {
      await init(); // Ensure initialization if not done globally
    }
    if (value is String) {
      return await _preferences!.setString(key, value);
    } else if (value is bool) {
      return await _preferences!.setBool(key, value);
    } else if (value is int) {
      return await _preferences!.setInt(key, value);
    } else if (value is double) {
      return await _preferences!.setDouble(key, value);
    }
    return false;
  }

  static dynamic getData({required String key}) {
    if (_preferences == null) {
      // This case should ideally not happen if init() is called in main
      // but for robustness, you might handle it.
      print('CacheHelper not initialized when trying to get data for key: $key');
      return null;
    }
    return _preferences!.get(key);
  }

  static Future<bool> removeData({required String key}) async {
    if (_preferences == null) {
      await init();
    }
    return await _preferences!.remove(key);
  }
}