//
// import '../cache_helper.dart'; // Adjust path if needed
//
// class AuthPreferencesService {
//   static const String _userTokenKey = 'user_token';
//   static const String _userEmailKey = 'user_email';
//   // ... other keys
//
//   static Future<void> saveUserSession({
//     required String token,
//     required String email,
//     String? password, // Assuming you save password only if "remember me"
//     String? userId,
//     String? firstName,
//     String? lastName,
//     bool rememberMe = false,
//   }) async {
//     await CacheHelper.saveData(key: _userTokenKey, value: token);
//     await CacheHelper.saveData(key: _userEmailKey, value: email);
//     // ... save other fields
//     if (rememberMe && password != null) {
//       // await CacheHelper.saveData(key: 'user_password', value: password);
//     }
//   }
//
//   static Future<String?> getUserToken() async {
//     return CacheHelper.getData(key: _userTokenKey) as String?;
//   }
//
// // ... other methods like clearUserSession, getLoggedInUser etc.
// }