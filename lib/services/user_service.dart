import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static Future<void> saveUserInfo(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("userId", userData["id"]);
    await prefs.setString("username", userData["username"]);
    await prefs.setString("email", userData["email"]);
    if (userData["phone"] != null) {
      await prefs.setString("phone", userData["phone"]);
    }
    if (userData["role"] != null) {
      await prefs.setString("role", userData["role"]);
    }
    if (userData["token"] != null) {
      await prefs.setString("token", userData["token"]);
    }
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("userId");
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("username");
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("email");
  }

  static Future<String?> getPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("phone");
  }

  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("role");
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}