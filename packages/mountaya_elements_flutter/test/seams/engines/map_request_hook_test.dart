import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/seams/contracts/request_answer.dart';
import 'package:mountaya_elements_flutter/src/seams/engines/map_request_hook.dart';
import 'package:mountaya_elements_flutter/src/seams/pigeon/messages.g.dart';

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

/// The prefix of the host API's channels.
const String _host =
    'dev.flutter.pigeon.mountaya_elements_flutter.MapRequestHostApi';

/// The channel the hook tells what it heard on.
const String _answered =
    'dev.flutter.pigeon.mountaya_elements_flutter.MapRequestFlutterApi.answered';

/// The native hook as a test plays it: every call it was handed, in order,
/// `setRules <map>`, `release <map>` or `releaseAll`, and the rules, the
/// reported patterns and the number of the credential of each map as it last
/// set them.
final class _NativeHook {
  _NativeHook() {
    _handle('setRules', (message) {
      if (message case [
        final int map,
        final int credential,
        final List<Object?> rules,
        final List<Object?> reported,
      ]) {
        calls.add('setRules $map');
        maps[map] = (
          rules.cast<MapHeaderRuleMessage>(),
          reported.cast<String>(),
        );
        credentials[map] = credential;
      }
    });
    _handle('release', (message) {
      if (message case [final int map]) {
        calls.add('release $map');
        maps.remove(map);
      }
    });
    _handle('releaseAll', (_) => calls.add('releaseAll'));
  }

  final List<String> calls = [];
  final Map<int, (List<MapHeaderRuleMessage>, List<String>)> maps = {};

  /// The number of the credential each map's rules give, by the map's number.
  final Map<int, int> credentials = {};

  void _handle(String method, void Function(Object? message) read) =>
      _messenger.setMockDecodedMessageHandler<Object?>(
        BasicMessageChannel<Object?>(
          '$_host.$method',
          MapRequestHostApi.pigeonChannelCodec,
        ),
        (message) async {
          read(message);
          return const <Object?>[];
        },
      );

  /// Whether each rule the map numbered [map] holds blocks the requests it
  /// finds, in order.
  List<bool> blocksOf(int map) => [
    for (final rule in maps[map]?.$1 ?? const <MapHeaderRuleMessage>[])
      rule.blocks,
  ];

  /// The patterns of the rules the map numbered [map] holds.
  List<String> patternsOf(int map) => [
    for (final rule in maps[map]?.$1 ?? const <MapHeaderRuleMessage>[])
      rule.pattern,
  ];

  Future<void> hear(List<MapAnswerMessage> answers) =>
      _messenger.handlePlatformMessage(
        _answered,
        MapRequestFlutterApi.pigeonChannelCodec.encodeMessage(<Object?>[
          answers,
        ]),
        (_) {},
      );

  static void clear() {
    for (final method in ['setRules', 'release', 'releaseAll']) {
      _messenger.setMockMessageHandler('$_host.$method', null);
    }
  }
}

MapRequestRule _rule(String pattern, {Map<String, String>? headers}) =>
    MapRequestRule(
      pattern: RegExp(pattern),
      headers: headers ?? {'X-Trace': pattern},
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(_NativeHook.clear);

  test(
    'hands the native side each rule\'s pattern as the platform reads it, '
    'its flags inline, once it let go of what a Dart side held before',
    () async {
      final native = _NativeHook();
      final hook = MapRequestHook();
      await hook.apply(
        Object(),
        [
          MapRequestRule(
            pattern: RegExp(r'^https://tiles\.example\.test/'),
            headers: const {'X-API-Key': 'pk_test_abc'},
          ),
          MapRequestRule(
            pattern: RegExp(
              'tiles.example',
              caseSensitive: false,
              multiLine: true,
              dotAll: true,
            ),
            headers: const {'X-Trace': 'on'},
          ),
        ],
        [RegExp(r'^https://tiles\.example\.test/zones/')],
        (_) {},
      );
      expect(native.calls, ['releaseAll', 'setRules 1']);
      final (rules, reported) =
          native.maps[1] ?? (const <MapHeaderRuleMessage>[], const <String>[]);
      expect(native.patternsOf(1), [
        r'^https://tiles\.example\.test/',
        '(?i)(?m)(?s)tiles.example',
      ]);
      expect(rules.first.headers, {'X-API-Key': 'pk_test_abc'});
      expect(reported, [r'^https://tiles\.example\.test/zones/']);
    },
  );

  test('every live map holds the hook under its own number, and lets go of '
      'it alone', () async {
    final native = _NativeHook();
    final hook = MapRequestHook();
    final first = Object();
    final second = Object();
    await hook.apply(first, [_rule('one')], const [], (_) {});
    await hook.apply(second, [_rule('two')], const [], (_) {});
    // The first map's rules change while the second holds the hook: both
    // stay held, each under its own number.
    await hook.apply(first, [_rule('one-again')], const [], (_) {});
    expect(native.calls, [
      'releaseAll',
      'setRules 1',
      'setRules 2',
      'setRules 1',
    ]);
    expect(native.patternsOf(1), ['one-again']);
    expect(native.patternsOf(2), ['two']);

    hook.release(second);
    hook.release(second);
    await pumpEventQueue();
    expect(native.calls.last, 'release 2');
    expect(native.maps.keys, [1]);
    expect(hook.toString(), 'MapRequestHook(maps: 1)');
  });

  test('an answer is told to every map that claims its address, to the one '
      'live map where none does, and to none where several are live', () async {
    final native = _NativeHook();
    final hook = MapRequestHook();
    final zones = Object();
    final trails = Object();
    final heardByZones = <RequestAnswer>[];
    final heardByTrails = <RequestAnswer>[];
    await hook.apply(
      zones,
      [_rule('zones')],
      const [],
      heardByZones.addAll,
      claims: (url) => url.contains('/zones/') || url.contains('/terrain/'),
    );

    // One live map hears what no map claims.
    await native.hear([
      MapAnswerMessage(url: 'https://fonts.example.test/0-255.pbf'),
    ]);
    expect(heardByZones, const [
      RequestAnswer('https://fonts.example.test/0-255.pbf', null),
    ]);

    await hook.apply(
      trails,
      [_rule('trails')],
      const [],
      heardByTrails.addAll,
      claims: (url) => url.contains('/trails/') || url.contains('/terrain/'),
    );
    heardByZones.clear();
    await native.hear([
      MapAnswerMessage(
        url: 'https://tiles.example.test/zones/1.pbf',
        status: 401,
      ),
      MapAnswerMessage(
        url: 'https://tiles.example.test/trails/1.pbf',
        status: 200,
      ),
      MapAnswerMessage(
        url: 'https://tiles.example.test/terrain/1.pbf',
        status: 403,
      ),
      MapAnswerMessage(
        url: 'https://fonts.example.test/0-255.pbf',
        status: 404,
      ),
    ]);
    expect(heardByZones, const [
      RequestAnswer('https://tiles.example.test/zones/1.pbf', 401),
      RequestAnswer('https://tiles.example.test/terrain/1.pbf', 403),
    ]);
    expect(
      heardByTrails,
      const [
        RequestAnswer('https://tiles.example.test/trails/1.pbf', 200),
        RequestAnswer('https://tiles.example.test/terrain/1.pbf', 403),
      ],
      reason:
          'a map hears none of another map\'s failures, and an answer '
          'no map claims is dropped where two are live',
    );

    // A map that let go hears nothing more.
    hook.release(zones);
    await native.hear([
      MapAnswerMessage(
        url: 'https://tiles.example.test/zones/2.pbf',
        status: 401,
      ),
    ]);
    expect(heardByZones, hasLength(2));
    expect(heardByTrails, hasLength(3));
    expect(
      heardByTrails.last,
      const RequestAnswer('https://tiles.example.test/zones/2.pbf', 401),
      reason: 'the one live map hears what no map claims',
    );
  });

  test('each map\'s rules reach the native side with the number of their '
      'credential, and every map that hears an answer hears it judged by the '
      'map that signed its request', () async {
    final native = _NativeHook();
    final hook = MapRequestHook();
    final zones = Object();
    final trails = Object();
    final heardByZones = <RequestAnswer>[];
    final heardByTrails = <RequestAnswer>[];
    bool claimsTiles(String url) => url.startsWith('https://tiles.');
    await hook.apply(
      zones,
      [_rule('zones')],
      const [],
      heardByZones.addAll,
      credential: 3,
      claims: claimsTiles,
    );
    await hook.apply(
      trails,
      [_rule('trails')],
      const [],
      heardByTrails.addAll,
      credential: 7,
      claims: claimsTiles,
    );
    await hook.apply(
      zones,
      [_rule('zones')],
      const [],
      heardByZones.addAll,
      credential: 4,
      claims: claimsTiles,
    );
    expect(native.credentials, {1: 4, 2: 7});

    await native.hear([
      MapAnswerMessage(
        url: 'https://tiles.example.test/zones/1.pbf',
        status: 401,
        map: 1,
        credential: 3,
      ),
      MapAnswerMessage(
        url: 'https://tiles.example.test/trails/1.pbf',
        status: 403,
        map: 2,
        credential: 7,
      ),
      MapAnswerMessage(url: 'https://tiles.example.test/base/1.pbf'),
      // A map this side never numbered: judged by no number.
      MapAnswerMessage(
        url: 'https://tiles.example.test/elsewhere/1.pbf',
        status: 401,
        map: 9,
        credential: 1,
      ),
    ]);
    const judged = [
      RequestAnswer(
        'https://tiles.example.test/zones/1.pbf',
        401,
        isSuperseded: true,
      ),
      RequestAnswer('https://tiles.example.test/trails/1.pbf', 403),
      RequestAnswer('https://tiles.example.test/base/1.pbf', null),
      RequestAnswer('https://tiles.example.test/elsewhere/1.pbf', 401),
    ];
    expect(heardByZones, judged);
    expect(
      heardByTrails,
      judged,
      reason:
          'a map hears the request another map signed judged by that map\'s '
          'number, not by its own',
    );

    // The signer lets go: an answer still on its way is judged by the number
    // its rules gave last.
    hook.release(zones);
    heardByTrails.clear();
    await native.hear([
      MapAnswerMessage(
        url: 'https://tiles.example.test/zones/2.pbf',
        status: 401,
        map: 1,
        credential: 4,
      ),
      MapAnswerMessage(
        url: 'https://tiles.example.test/zones/3.pbf',
        status: 401,
        map: 1,
        credential: 3,
      ),
    ]);
    expect(heardByTrails, const [
      RequestAnswer('https://tiles.example.test/zones/2.pbf', 401),
      RequestAnswer(
        'https://tiles.example.test/zones/3.pbf',
        401,
        isSuperseded: true,
      ),
    ]);
  });

  test('the first rule, the client\'s, blocks the requests it finds where '
      'the map asks, and no other rule does', () async {
    final native = _NativeHook();
    final hook = MapRequestHook();
    final owner = Object();
    await hook.apply(
      owner,
      [_rule(r'^https://tiles\.example\.test/'), _rule('app')],
      const [],
      (_) {},
      blocksFirst: true,
    );
    expect(native.blocksOf(1), [true, false]);
    await hook.apply(
      owner,
      [_rule(r'^https://tiles\.example\.test/'), _rule('app')],
      const [],
      (_) {},
    );
    expect(native.blocksOf(1), [false, false]);
    hook.release(owner);
  });

  test('a TileJSON\'s credit is told to every live map, whichever claims its '
      'address, with what the answer held', () async {
    final native = _NativeHook();
    final hook = MapRequestHook();
    final first = <RequestAnswer>[];
    final second = <RequestAnswer>[];
    await hook.apply(
      Object(),
      [_rule('one')],
      const [],
      first.addAll,
      claims: (url) => url.contains('/one/'),
    );
    await hook.apply(
      Object(),
      [_rule('two')],
      const [],
      second.addAll,
      claims: (url) => url.contains('/two/'),
    );
    await native.hear([
      MapAnswerMessage(
        url: 'https://tiles.example.test/sources/openmaptiles.json',
        status: 200,
        attribution: '© OpenStreetMap contributors',
      ),
      MapAnswerMessage(
        url: 'https://tiles.example.test/elsewhere/1.pbf',
        status: 404,
      ),
    ]);
    const credited = RequestAnswer(
      'https://tiles.example.test/sources/openmaptiles.json',
      200,
      attribution: '© OpenStreetMap contributors',
    );
    // The failure no map claims reaches none of the two live maps.
    expect(first, const [credited]);
    expect(second, const [credited]);
  });

  test('where no native side answers, nothing is hooked and nothing is '
      'thrown', () async {
    final hook = MapRequestHook();
    final owner = Object();
    await hook.apply(owner, [_rule('tiles')], const [], (_) {});
    expect(hook.toString(), 'MapRequestHook(maps: 1)');
    hook.release(owner);
    await pumpEventQueue();
    expect(hook.toString(), 'MapRequestHook(maps: 0)');
  });
}
