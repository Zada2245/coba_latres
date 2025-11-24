// lib/controllers/auth_controller.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController {
  static final Box _box = Hive.box('userBox');

  // Simpan User Baru (Register)
  static bool register(String username, String password) {
    if (username.isEmpty || password.isEmpty) return false;
    _box.put(username, password); // Simpan ke Hive
    return true;
  }

  // Cek Login
  static Future<bool> login(String username, String password) async {
    // Validasi dengan data di Hive
    if (_box.containsKey(username) && _box.get(username) == password) {
      // Jika cocok, simpan session
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLogin', true);
      await prefs.setString('username', username);
      return true;
    }
    return false;
  }

  // Logout
  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Hapus session dan cart
  }

  // Ambil data user yang sedang login
  static Future<String> getCurrentUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('username') ?? "Guest";
  }
}
