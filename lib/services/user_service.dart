import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static Future<void> saveUserInfo(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("userId", userData["id"]);
    await prefs.setString("username", userData["username"]);
    await prefs.setString("email", userData["email"]);
    if (userData["token"] != null) {
      await prefs.setString("token", userData["token"]);
    }
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("userId");
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
