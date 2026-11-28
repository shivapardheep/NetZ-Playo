import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthService extends ChangeNotifier {
  static const _base = 'http://127.0.0.1:8095';

  Map<String, dynamic>? _user;
  String? _token;
  bool _loading = false;
  String? _error;

  Map<String, dynamic>? get user => _user;
  bool get loggedIn => _user != null;
  bool get loading => _loading;
  String? get error => _error;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<void> tryRestore() async {
    _loading = true;
    notifyListeners();
    try {
      final res = await http
          .get(Uri.parse('$_base/api/me'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        _user = Map<String, dynamic>.from(jsonDecode(res.body) as Map);
      }
    } catch (_) {
      // no saved session — stay logged out
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) =>
      _submit('/api/auth/login', {'email': email, 'password': password});

  Future<void> register(String name, String email, String password) =>
      _submit('/api/auth/register', {
        'name': name,
        'email': email,
        'password': password,
        'accepted': true,
        'adult': true,
      });

  Future<void> _submit(String path, Map<String, dynamic> body) async {
    _error = null;
    _loading = true;
    notifyListeners();
    try {
      final res = await http
          .post(Uri.parse('$_base$path'),
              headers: _headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      final data = Map<String, dynamic>.from(jsonDecode(res.body) as Map);
      if (res.statusCode >= 400) {
        _error = data['error'] as String? ?? 'Please try again.';
      } else {
        _token = data['token'] as String?;
        _user = Map<String, dynamic>.from(data['user'] as Map);
      }
    } on Exception {
      _error = 'Could not reach Net Z. Check the server and try again.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> forgotPassword(String email) async {
    _error = null;
    _loading = true;
    notifyListeners();
    try {
      final res = await http
          .post(Uri.parse('$_base/api/auth/forgot-password'),
              headers: _headers, body: jsonEncode({'email': email}))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode >= 400) {
        final data = Map<String, dynamic>.from(jsonDecode(res.body) as Map);
        _error = data['error'] as String? ?? 'Please try again.';
        return false;
      }
      return true;
    } on Exception {
      _error = 'Could not reach Net Z. Check the server and try again.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await http
          .post(Uri.parse('$_base/api/auth/logout'),
              headers: _headers, body: '{}')
          .timeout(const Duration(seconds: 10));
    } catch (_) {}
    _token = null;
    _user = null;
    _error = null;
    notifyListeners();
  }
}
