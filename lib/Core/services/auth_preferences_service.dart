
import '../utils/cache_helper.dart'; // Adjust path if needed

class AuthPreferencesService {
  static const String _tokenKey = 'user_token'; // Changed from auth_token to user_token for consistency with CacheHelper usage
  static const String _emailKey = 'user_email';
  static const String _passwordKey = 'user_password';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _rememberMeKey = 'remember_me';
  static const String _userIdKey = 'user_id';
  static const String _firstNameKey = 'user_first_name';
  static const String _lastNameKey = 'user_last_name';

  // Save user session
  static Future<void> saveUserSession({
    required String token,
    required String email,
    String? password,
    String? userId,
    required String firstName,
    required String lastName,
    bool rememberMe = false,
  }) async {
    await CacheHelper.saveData(key: _tokenKey, value: token);
    await CacheHelper.saveData(key: _emailKey, value: email);
    await CacheHelper.saveData(key: _isLoggedInKey, value: true);
    await CacheHelper.saveData(key: _rememberMeKey, value: rememberMe);
    await CacheHelper.saveData(key: _firstNameKey, value: firstName);
    await CacheHelper.saveData(key: _lastNameKey, value: lastName);

    if (userId != null) {
      await CacheHelper.saveData(key: _userIdKey, value: userId);
    }

    if (rememberMe && password != null) {
      await CacheHelper.saveData(key: _passwordKey, value: password);
    }
  }

  // Get user session
  static Future<Map<String, dynamic>> getUserSession() async {
    // Note: CacheHelper.getData returns dynamic, so type casting is needed.
    // Provide default values if data is null.
    return {
      'token': CacheHelper.getData(key: _tokenKey) as String?,
      'email': CacheHelper.getData(key: _emailKey) as String?,
      'password': CacheHelper.getData(key: _passwordKey) as String?,
      'userId': CacheHelper.getData(key: _userIdKey) as String?,
      'firstName': CacheHelper.getData(key: _firstNameKey) as String?,
      'lastName': CacheHelper.getData(key: _lastNameKey) as String?,
      'isLoggedIn': CacheHelper.getData(key: _isLoggedInKey) as bool? ?? false,
      'rememberMe': CacheHelper.getData(key: _rememberMeKey) as bool? ?? false,
    };
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    return CacheHelper.getData(key: _isLoggedInKey) as bool? ?? false;
  }

  // Get user token directly
  static Future<String?> getUserToken() async {
    return CacheHelper.getData(key: _tokenKey) as String?;
  }

  // Check if remember me is enabled
  static Future<bool> isRememberMeEnabled() async {
    return CacheHelper.getData(key: _rememberMeKey) as bool? ?? false;
  }

  // Get saved credentials (email and password)
  static Future<Map<String, String?>> getSavedCredentials() async {
    return {
      'email': CacheHelper.getData(key: _emailKey) as String?,
      'password': CacheHelper.getData(key: _passwordKey) as String?,
    };
  }

  // Clear user session (keeps remember me credentials if enabled)
  static Future<void> clearUserSession() async {
    await CacheHelper.removeData(key: _tokenKey);
    await CacheHelper.removeData(key: _isLoggedInKey);
    await CacheHelper.removeData(key: _userIdKey);
    await CacheHelper.removeData(key: _firstNameKey);
    await CacheHelper.removeData(key: _lastNameKey);

    // Only clear email and password if "remember me" is NOT enabled
    if (!(await isRememberMeEnabled())) {
      await CacheHelper.removeData(key: _emailKey);
      await CacheHelper.removeData(key: _passwordKey);
    }
  }

  // Clear all authentication-related data
  static Future<void> clearAllAuthData() async {
    await CacheHelper.removeData(key: _tokenKey);
    await CacheHelper.removeData(key: _emailKey);
    await CacheHelper.removeData(key: _passwordKey);
    await CacheHelper.removeData(key: _isLoggedInKey);
    await CacheHelper.removeData(key: _rememberMeKey);
    await CacheHelper.removeData(key: _userIdKey);
    await CacheHelper.removeData(key: _firstNameKey);
    await CacheHelper.removeData(key: _lastNameKey);
  }
}
