import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores usernames and password hashes on device (demo/local only — not a replacement for a real backend).
class LocalAuthService {
  static const _keyUsers = 'local_auth_users_v1';

  String _hash(String username, String password) {
    final bytes = utf8.encode('tido.v1|$username|$password');
    return sha256.convert(bytes).toString();
  }

  Future<Map<String, String>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUsers);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return {};
    return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
  }

  Future<void> _saveUsers(Map<String, String> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsers, jsonEncode(users));
  }

  /// Returns error message or null on success.
  Future<String?> register(String username, String password, String confirmPassword) async {
    final u = username.trim().toLowerCase();
    if (u.isEmpty || password.isEmpty) {
      return 'Enter a username and password';
    }
    if (u.length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match';
    }
    final users = await _loadUsers();
    if (users.containsKey(u)) {
      return 'That username is already taken';
    }
    users[u] = _hash(u, password);
    await _saveUsers(users);
    return null;
  }

  /// Returns error message or null on success.
  Future<String?> signIn(String username, String password) async {
    final u = username.trim().toLowerCase();
    if (u.isEmpty || password.isEmpty) {
      return 'Enter your username and password';
    }
    final users = await _loadUsers();
    final stored = users[u];
    if (stored == null || stored != _hash(u, password)) {
      return 'Invalid username or password';
    }
    return null;
  }
}
