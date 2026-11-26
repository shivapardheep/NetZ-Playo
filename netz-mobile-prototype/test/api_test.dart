import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:netz_mobile_prototype/api.dart';

http.Response reply(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

void main() {
  test('sign-in waits for an old refresh and loads the new account', () async {
    final oldCatalog = Completer<http.Response>();
    var catalogCalls = 0;
    final signedIn = Completer<void>();
    final api = NetzApi(
      baseUrl: 'http://localhost',
      client: MockClient((request) async {
        switch (request.url.path) {
          case '/api/catalog':
            if (++catalogCalls == 1) return oldCatalog.future;
            return reply({'version': 'current'});
          case '/api/auth/login':
            return reply({
              'token': 'new-token',
              'user': {'id': 'new-user'},
            });
          case '/api/me':
            expect(request.headers['Authorization'], 'Bearer new-token');
            return reply({'id': 'new-user'});
          case '/api/account':
            return reply({
              'bookings': [
                {'id': 'new-booking'},
              ],
            });
          default:
            throw StateError(request.url.path);
        }
      }),
    );
    addTearDown(api.dispose);
    api.addListener(() {
      if (api.user?['id'] == 'new-user' && !signedIn.isCompleted) {
        signedIn.complete();
      }
    });
    final oldRefresh = api.refresh();
    final login = api.signIn({'email': 'test@example.com', 'password': 'test'});
    await signedIn.future;
    expect(api.account, isEmpty);
    oldCatalog.complete(reply({'version': 'obsolete'}));
    await Future.wait([oldRefresh, login]);
    expect(api.catalog['version'], 'current');
    expect(api.account['bookings'][0]['id'], 'new-booking');
    expect(catalogCalls, 2);
  });

  test('expired account response cannot restore the preceding user', () async {
    final api = NetzApi(
      baseUrl: 'http://localhost',
      client: MockClient(
        (request) async => switch (request.url.path) {
          '/api/catalog' => reply({}),
          '/api/me' => reply({'id': 'expired-user'}),
          '/api/account' => reply({'error': 'Session expired'}, 401),
          _ => throw StateError(request.url.path),
        },
      ),
    );
    addTearDown(api.dispose);
    api.user = {'id': 'expired-user'};
    api.token = 'expired-token';
    api.account = {'private': 'old data'};
    await api.refresh();
    expect(api.user, isNull);
    expect(api.token, isNull);
    expect(api.account, isEmpty);
  });

  test(
    'late private account response cannot restore data after logout',
    () async {
      final oldAccount = Completer<http.Response>();
      final accountRequested = Completer<void>();
      final signedOut = Completer<void>();
      final api = NetzApi(
        baseUrl: 'http://localhost',
        client: MockClient((request) async {
          switch (request.url.path) {
            case '/api/catalog':
              return reply({});
            case '/api/me':
              return reply({'id': 'old-user'});
            case '/api/account':
              accountRequested.complete();
              return oldAccount.future;
            case '/api/auth/logout':
              return reply({'ok': true});
            default:
              throw StateError(request.url.path);
          }
        }),
      );
      addTearDown(api.dispose);
      api.user = {'id': 'old-user'};
      api.token = 'old-token';
      api.addListener(() {
        if (api.user == null && !signedOut.isCompleted) signedOut.complete();
      });
      final oldRefresh = api.refresh();
      await accountRequested.future;
      final logout = api.signOut();
      await signedOut.future;
      oldAccount.complete(reply({'private': 'old data'}));
      await Future.wait([oldRefresh, logout]);
      expect(api.user, isNull);
      expect(api.token, isNull);
      expect(api.account, isEmpty);
    },
  );
}
