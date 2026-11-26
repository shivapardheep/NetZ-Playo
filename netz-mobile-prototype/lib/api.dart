import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

typedef Json = Map<String, dynamic>;

class ApiFailure implements Exception {
  const ApiFailure(this.message, this.status);
  final String message;
  final int status;
  @override
  String toString() => message;
}

class NetzApi extends ChangeNotifier {
  NetzApi({http.Client? client, String? baseUrl})
    : client = client ?? http.Client(),
      baseUrl =
          baseUrl ?? const String.fromEnvironment('API_URL', defaultValue: '') {
    if (this.baseUrl.isEmpty) {
      this.baseUrl = kIsWeb ? Uri.base.origin : 'http://127.0.0.1:8095';
    }
  }
  final http.Client client;
  late String baseUrl;
  String? token;
  Json? user;
  Json catalog = {}, account = {};
  String? connectionError;
  bool ready = false, _disposed = false;
  Future<void>? _refreshTask;
  int _generation = 0;
  Timer? _poll;
  final _random = Random.secure();
  String requestKey() => List.generate(
    20,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  List<Json> list(Json source, String key) =>
      (source[key] as List? ?? []).map((e) => Json.from(e as Map)).toList();
  List<Json> get venues => list(catalog, 'venues');
  List<Json> get products => list(catalog, 'products');
  List<Json> get games => list(catalog, 'games');
  List<Json> get matches => list(catalog, 'matches');
  List<Json> get tournaments => list(catalog, 'tournaments');
  List<Json> get grants => user == null ? [] : list(user!, 'grants');
  bool has(String role, [String? scope]) => grants.any(
    (g) =>
        g['role'] == role &&
        (scope == null || g['scope'] == '*' || g['scope'] == scope),
  );
  bool coachPrivilege(String privilege, [String? scope]) {
    final branches = scope == null ? grants.map((grant) => grant['scope'] as String).toSet() : {scope};
    return branches.any((branch) => has('coach', branch) && (has('chief_coach', branch) || (has('head_coach', branch) && has(privilege, branch))));
  }
  Future<dynamic> request(
    String path, {
    String method = 'GET',
    Json? body,
    String? key,
  }) async {
    final req = http.Request(method, Uri.parse('$baseUrl/api$path'));
    req.headers.addAll({
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      'Idempotency-Key': ?key,
    });
    if (body != null) req.body = jsonEncode(body);
    try {
      final response = await http.Response.fromStream(await client.send(req))
          .timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body);
      if (response.statusCode >= 400) {
        throw ApiFailure(
          data['error'] ?? 'Please try again.',
          response.statusCode,
        );
      }
      return data;
    } on ApiFailure {
      rethrow;
    } on TimeoutException {
      throw const ApiFailure(
        'Connection timed out. The request may have arrived. Retry with the same details.',
        0,
      );
    } catch (_) {
      throw const ApiFailure(
        'Could not reach Net Z. Check the local server and try again.',
        0,
      );
    }
  }

  Future<void> initialize({bool polling = true}) async {
    try {
      user = Json.from(await request('/me'));
    } on ApiFailure catch (e) {
      if (e.status != 401) connectionError = e.message;
    }
    await refresh();
    if (polling && !_disposed) {
      _poll = Timer.periodic(const Duration(seconds: 5), (_) => refresh());
    }
  }

  Future<void> refresh() {
    if (_disposed) return Future.value();
    return _refreshTask ??= _load().whenComplete(() => _refreshTask = null);
  }

  Future<void> _load() async {
    final generation = _generation;
    try {
      final nextCatalog = Json.from(await request('/catalog'));
      Json? nextUser, nextAccount;
      if (user != null) {
        try {
          nextUser = Json.from(await request('/me'));
          nextAccount = Json.from(await request('/account'));
        } on ApiFailure catch (e) {
          if (e.status == 401) {
            if (generation == _generation) {
              token = null;
              user = null;
              account = {};
              nextUser = null;
              nextAccount = null;
            }
          } else {
            rethrow;
          }
        }
      }
      if (!_disposed && generation == _generation) {
        catalog = nextCatalog;
        if (nextUser != null) user = nextUser;
        if (nextAccount != null) account = nextAccount;
        connectionError = null;
      }
    } on ApiFailure catch (e) {
      if (generation == _generation) connectionError = e.message;
    } finally {
      if (!_disposed) {
        ready = true;
        notifyListeners();
      }
    }
  }

  Future<void> signIn(Json fields, {bool register = false}) async {
    final response = await request(
      register ? '/auth/register' : '/auth/login',
      method: 'POST',
      body: fields,
    );
    _generation++;
    token = response['token'];
    user = Json.from(response['user']);
    account = {};
    notifyListeners();
    await _refreshTask;
    await refresh();
  }

  Future<void> signOut() async {
    await request('/auth/logout', method: 'POST', body: {});
    _generation++;
    token = null;
    user = null;
    account = {};
    notifyListeners();
    await _refreshTask;
    await refresh();
  }

  Future<void> saveProfile(Json fields) async {
    final generation = _generation;
    final updated = Json.from(
      await request('/me', method: 'PATCH', body: fields),
    );
    if (generation == _generation && !_disposed) {
      user = updated;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _poll?.cancel();
    client.close();
    super.dispose();
  }
}
