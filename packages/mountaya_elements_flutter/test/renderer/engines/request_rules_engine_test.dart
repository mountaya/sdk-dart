import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/src/transport/rules/client_identity.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/request_rules_engine.dart';

/// A session source whose snapshot a test moves.
final class _Sessions implements SessionTokenSource {
  final StreamController<SessionSnapshot> _changes =
      StreamController<SessionSnapshot>.broadcast(sync: true);

  @override
  SessionSnapshot snapshot = const SessionSnapshot(token: 'sess_one');

  @override
  Stream<SessionSnapshot> subscribe() => _changes.stream;

  void move(SessionSnapshot next) {
    snapshot = next;
    _changes.add(next);
  }
}

Mountaya _client(Credential credential, {BaseUrls? baseUrls}) => Mountaya(
  credential: credential,
  language: 'fr',
  baseUrls: baseUrls,
  httpClient: MockClient((_) async => http.Response('{}', 404)),
);

void main() {
  test('the credential, the language and the SDK go to the Tile API origin '
      'alone, and the app\'s rules follow them', () async {
    final sent = <(List<MapRequestRule>, List<RegExp>)>[];
    final client = _client(
      Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: const SessionToken.value('sess_abc'),
      ),
    );
    final app = MapRequestRule(
      pattern: RegExp(r'^https://tiles\.example\.test/'),
      headers: const {'X-Trace': 'on', 'x-api-key': 'pk_app'},
    );
    final rules = RequestRulesEngine(
      client,
      send: (rules, reported, _, _) async => sent.add((rules, reported)),
      appRules: [app],
    );
    await rules.start();
    expect(sent, hasLength(1));
    final (values, reported) = sent.single;
    expect(values, hasLength(2));
    final [own, theirs] = values;
    expect(own.pattern.pattern, r'^https://tiles\.mountaya\.com(?:[/?#]|$)');
    expect(own.headers, {
      'X-API-Key': 'pk_test_abc',
      'X-Session-Token': 'sess_abc',
      'Accept-Language': 'fr',
      'X-Mountaya-Client': clientIdentity,
    });
    // The app's rule comes after the client's, so its header stands over it.
    expect(theirs, app);
    // No source of the map's own is drawn yet, so no success is reported.
    expect(reported, isEmpty);
    final pattern = own.pattern;
    expect(
      pattern.hasMatch('https://tiles.mountaya.com/v1/tiles/1/2/3'),
      isTrue,
    );
    expect(pattern.hasMatch('https://tiles.mountaya.com'), isTrue);
    expect(pattern.hasMatch('https://tiles.mountaya.com.evil.test/'), isFalse);
    expect(
      pattern.hasMatch('https://fonts.example.test/tiles.mountaya.com'),
      isFalse,
    );

    // The same rules are not sent again.
    await rules.start();
    expect(sent, hasLength(1));
    rules.close();
    unawaited(client.close());
  });

  test('a moved origin is the one the pattern anchors to', () async {
    final sent = <List<MapRequestRule>>[];
    final client = _client(
      Credential.publishable(key: 'pk_test_abc'),
      baseUrls: BaseUrls(tiles: Uri.parse('https://maps.example.test:8443/t/')),
    );
    final rules = RequestRulesEngine(
      client,
      send: (rules, _, _, _) async => sent.add(rules),
    );
    await rules.start();
    expect(
      sent.single.single.pattern.pattern,
      r'^https://maps\.example\.test:8443/t(?:[/?#]|$)',
    );
    rules.close();
    unawaited(client.close());
  });

  test(
    'a refreshed token is sent again, only where the rules change',
    () async {
      final sent = <Map<String, String>>[];
      final sessions = _Sessions();
      final client = _client(
        Credential.publishable(
          key: 'pk_test_abc',
          sessionToken: SessionToken.source(sessions),
        ),
      );
      final rules = RequestRulesEngine(
        client,
        send: (rules, _, _, _) async => sent.add(rules.first.headers),
      );
      await rules.start();
      expect(sent.single['X-Session-Token'], 'sess_one');

      sessions.move(const SessionSnapshot(token: 'sess_two'));
      await Future<void>.delayed(Duration.zero);
      expect(sent.last['X-Session-Token'], 'sess_two');
      expect(sent, hasLength(2));

      sessions.move(
        const SessionSnapshot(token: 'sess_two', userId: 'same-token'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(sent, hasLength(2));

      // A token the client refuses is never sent: the key goes alone.
      sessions.move(const SessionSnapshot(token: 'not-a-session'));
      await Future<void>.delayed(Duration.zero);
      expect(sent.last, {
        'X-API-Key': 'pk_test_abc',
        'Accept-Language': 'fr',
        'X-Mountaya-Client': clientIdentity,
      });

      // Closed, it follows no change.
      rules.close();
      sessions.move(const SessionSnapshot(token: 'sess_three'));
      await Future<void>.delayed(Duration.zero);
      expect(sent, hasLength(3));
      unawaited(client.close());
    },
  );

  test('the successes reported are those under the templates handed, sent '
      'again only as they change', () async {
    final sent = <List<String>>[];
    final client = _client(Credential.publishable(key: 'pk_test_abc'));
    final rules = RequestRulesEngine(
      client,
      send: (_, reported, _, _) async =>
          sent.add([for (final pattern in reported) pattern.pattern]),
    )..report(['https://tiles.mountaya.com/v1/tiles/zones/']);
    await rules.start();
    expect(sent, [
      [r'^https://tiles\.mountaya\.com/v1/tiles/zones/'],
    ]);
    final reported = RegExp(sent.single.single);
    expect(
      reported.hasMatch('https://tiles.mountaya.com/v1/tiles/zones/1/2/3.pbf'),
      isTrue,
    );
    expect(
      reported.hasMatch('https://tiles.mountaya.com/v1/terrain/1/2/3.pbf'),
      isFalse,
      reason: 'a base map\'s tile is never reported',
    );

    rules.report(['https://tiles.mountaya.com/v1/tiles/zones/']);
    await pumpEventQueue();
    expect(sent, hasLength(1));
    rules.report([
      'https://tiles.mountaya.com/v1/tiles/zones/',
      'https://tiles.example.test/trails/',
    ]);
    await pumpEventQueue();
    expect(sent.last, [
      r'^https://tiles\.mountaya\.com/v1/tiles/zones/',
      r'^https://tiles\.example\.test/trails/',
    ]);
    rules.close();
    unawaited(client.close());
  });

  test('a refresh reads the credential again, and hands the hook the rules '
      'only where they changed', () async {
    final sent = <Map<String, String>>[];
    var visitor = 'visitor=1';
    final client = _client(
      Credential.share(token: 'share_abc', cookies: (_) => visitor),
    );
    final rules = RequestRulesEngine(
      client,
      send: (rules, _, _, _) async => sent.add(rules.first.headers),
    );
    expect(rules.refresh(), isNull, reason: 'nothing is sent before start');
    await rules.start();
    expect(sent.single['Cookie'], 'visitor=1');
    expect(rules.refresh(), isNull);
    expect(sent, hasLength(1));

    visitor = 'visitor=2';
    final held = rules.refresh();
    expect(held, isNotNull);
    await held;
    expect(sent.last['Cookie'], 'visitor=2');
    expect(sent.last['X-Share-Token'], 'share_abc');
    rules.close();
    expect(rules.refresh(), isNull, reason: 'nothing is sent once closed');
    unawaited(client.close());
  });

  test('a visitor\'s cookie the client refuses is never sent: the share token '
      'goes alone until a cookie passes', () async {
    final sent = <Map<String, String>>[];
    var visitor = 'visitor=Zoé';
    final client = _client(
      Credential.share(token: 'share_abc', cookies: (_) => visitor),
    );
    final rules = RequestRulesEngine(
      client,
      send: (rules, _, _, _) async => sent.add(rules.first.headers),
    );
    await rules.start();
    expect(sent.single, {
      'X-Share-Token': 'share_abc',
      'Accept-Language': 'fr',
      'X-Mountaya-Client': clientIdentity,
    });

    visitor = 'visitor=7';
    await rules.refresh();
    expect(sent.last['Cookie'], 'visitor=7');
    expect(sent.last['X-Share-Token'], 'share_abc');
    rules.close();
    unawaited(client.close());
  });

  test('a read of the client\'s credential that throws blocks the map\'s '
      'requests to the Tile API and holds what it threw, until a read '
      'answers', () async {
    final sent = <(Map<String, String>, bool)>[];
    final locked = StateError('the cookie jar is locked');
    var isLocked = true;
    final client = _client(
      Credential.share(
        token: 'share_abc',
        cookies: (_) => isLocked ? throw locked : 'visitor=1',
      ),
    );
    final rules = RequestRulesEngine(
      client,
      send: (rules, _, _, blocks) async =>
          sent.add((rules.first.headers, blocks)),
    );
    await rules.start();
    // The client's rule blocks every request it finds, and carries no
    // credential should a platform send one all the same.
    expect(sent.single.$1, {
      'Accept-Language': 'fr',
      'X-Mountaya-Client': clientIdentity,
    });
    expect(sent.single.$2, isTrue);
    expect(rules.unreadable, same(locked));

    isLocked = false;
    await rules.refresh();
    expect(sent.last.$1, {
      'X-Share-Token': 'share_abc',
      'Accept-Language': 'fr',
      'X-Mountaya-Client': clientIdentity,
      'Cookie': 'visitor=1',
    });
    expect(sent.last.$2, isFalse);
    expect(rules.unreadable, isNull);
    rules.close();
    unawaited(client.close());
  });

  test('the client\'s headers are numbered with each sending, the number '
      'moving on only as they change', () async {
    final sent = <(String?, int)>[];
    var visitor = 'visitor=1';
    final client = _client(
      Credential.share(token: 'share_abc', cookies: (_) => visitor),
    );
    final rules = RequestRulesEngine(
      client,
      send: (rules, _, credential, _) async =>
          sent.add((rules.first.headers['Cookie'], credential)),
    );
    expect(rules.credential, 0, reason: 'nothing is numbered before start');
    await rules.start();
    expect(sent.single, ('visitor=1', 1));
    expect(rules.credential, 1);

    // New templates send the rules again under the same headers.
    rules.report(['https://tiles.mountaya.com/v1/tiles/zones/']);
    await rules.held;
    expect(sent.last, ('visitor=1', 1));

    visitor = 'visitor=2';
    await rules.refresh();
    expect(sent.last, ('visitor=2', 2));
    expect(rules.credential, 2);
    expect(sent, hasLength(3));
    rules.close();
    unawaited(client.close());
  });

  test('a send that fails is made again at the next change', () async {
    final sessions = _Sessions();
    final client = _client(
      Credential.publishable(
        key: 'pk_test_abc',
        sessionToken: SessionToken.source(sessions),
      ),
    );
    var fails = true;
    var sends = 0;
    final rules = RequestRulesEngine(
      client,
      send: (_, _, _, _) async {
        sends += 1;
        if (fails) throw StateError('no hook');
      },
    );
    await rules.start();
    fails = false;
    await rules.start();
    expect(sends, 2);
    rules.close();
    unawaited(client.close());
  });
}
