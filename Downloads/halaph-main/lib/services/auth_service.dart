import 'package:shared_preferences/shared_preferences.dart';

class User {
  final String email;
  final String name;
  User({required this.email, required this.name});
}

class AuthService {
  static const _emailKey = 'auth_user_email';
  static const _nameKey = 'auth_user_name';
  static const _tokenKey = 'auth_token';

  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_emailKey);
    final name = prefs.getString(_nameKey);
    if (email != null && name != null) {
      return User(email: email, name: name);
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey) != null;
  }

  Future<User?> login(String email, String password) async {
    // Simple mock authentication: any non-empty credentials succeed
    if (email.isNotEmpty && password.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_emailKey, email);
      await prefs.setString(_nameKey, email.split('@').first);
      await prefs.setString(_tokenKey, 'mock-token');
      return User(email: email, name: email.split('@').first);
    }
    return null;
  }

  Future<void> register(String email, String password) async {
    // For mock, just save credentials and login token
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email);
    await prefs.setString(_nameKey, email.split('@').first);
    await prefs.setString(_tokenKey, 'mock-token');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_tokenKey);
  }
}
