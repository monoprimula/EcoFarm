import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  static Future<void> saveUserInfo(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString("userId", userData["_id"] ?? userData["id"] ?? "");
    await prefs.setString("username", userData["username"] ?? "");
    await prefs.setString("email", userData["email"] ?? "");
    
    if (userData["role"] != null) {
      await prefs.setString("role", userData["role"]);
    }
    
    if (userData["token"] != null) {
      await prefs.setString("token", userData["token"]);
    }
    
    if (userData["phone"] != null) {
      await prefs.setString("phone", userData["phone"]);
    }
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("userId");
  }

  static Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("role");
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("username");
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("email");
  }

  static Future<String?> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("phone");
  }

  static Future<String?> getUserToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  static Future<Map<String, String?>> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      "userId": prefs.getString("userId"),
      "username": prefs.getString("username"),
      "email": prefs.getString("email"),
      "role": prefs.getString("role"),
      "token": prefs.getString("token"),
      "phone": prefs.getString("phone"),
    };
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}