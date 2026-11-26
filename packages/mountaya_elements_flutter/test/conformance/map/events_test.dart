/// What a map tells, run through the published libraries alone, the engine
/// drawing on the scripted surface.
///
/// `map.events.access-refused` proves accessRefusalStatus,
/// isCredentialRefusal and layersManifestAddress, and
/// `map.events.access-standing` accessStandingAfter and isCredentialRefusal,
/// each through `MapEngine`. A renderer's failure plays the credential its
/// request left with, `sentUnder`, as the live renderer reports it to the
/// engine, whose rules tell a refusal of one the client no longer sends to
/// nobody.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';
import 'renderer_fixtures.dart';

/// The origin of the page a case plays on where it states no `pageOrigin`:
/// one no address of such a case shares, so every address it tells is told
/// whole.
const String _anyPageOrigin = 'https://page.test';

void main() {
  conformance('map.events.pointer', (c) async {
    final input = c.inputMap;
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    placeLayers(input, map);
    final events = await told(map, () {
      for (final written in listOf(input['steps'])) {
        final step = objectOf(written);
        final point = numbersOf(step['point']);
        final position = numbersOf(step['lngLat']);
        final taken = step['taken'] == true;
        surface.rendered = featuresOf(step, 'under');
        if (taken) map.beginWaypointEdit('taking');
        switch (textOf(step['step'])) {
          case 'click':
            surface.tap(point, position);
          case 'contextmenu':
            surface.longTap(point, position);
          case final other:
            fail('no gesture is called `$other`');
        }
        if (taken) map.endWaypointEdit();
      }
    });
    map.close();
    expectAgrees([
      for (final event in events)
        switch (event) {
          MapEventTap(:final tap) => gestureJson('click', tap),
          MapEventLongTap(:final tap) => gestureJson('contextmenu', tap),
          MapEventFeatureTap(:final position, :final features) => {
            'event': 'featureclick',
            'features': [for (final feature in features) featureJson(feature)],
            'lngLat': position,
          },
          _ => fail('a gesture told $event'),
        },
    ], c.expect);
  });

  conformance('map.events.feature-hover', (c) async {
    expectAgrees(c.fixture.constants?['bands'], {
      'itineraryLine': LayerRank.itineraryLine.rank,
      'itineraryPoint': LayerRank.itineraryPoint.rank,
    });
    final input = c.inputMap;
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    placeLayers(input, map);
    final events = await told(map, () {
      for (final written in listOf(input['steps'])) {
        final step = objectOf(written);
        switch (textOf(step['step'])) {
          case 'move':
            surface
              ..rendered = featuresOf(step, 'under')
              ..hover(numbersOf(step['point']), numbersOf(step['lngLat']));
          case 'frame':
            surface.drawFrame();
          case 'leave':
            surface.leave(numbersOf(step['point']), numbersOf(step['lngLat']));
          case final other:
            fail('no step is called `$other`');
        }
      }
    });
    map.close();
    expectAgrees([
      for (final event in events)
        switch (event) {
          MapEventFeatureHover(:final position, :final features) => {
            'features': [for (final feature in features) featureJson(feature)],
            'lngLat': position,
          },
          _ => fail('a hover told $event'),
        },
    ], c.expect);
  });

  // A case played through the live renderer compiles the renderer and its
  // hook the first time it runs, which a loaded machine stretches past the
  // runner's default timeout, so its cases take four times it.
  conformance('map.events.access-refused', (c) async {
    expectAgrees(c.fixture.constants, {
      'manifestPath': await _manifestPath(),
      'refusalStatuses': await _refusingStatuses(),
    });
    final input = c.inputMap;
    final failure = objectOf(input['failure']);
    final written = failure['status'];
    final status = written is num && written == written.roundToDouble()
        ? written.toInt()
        : null;
    // A case is played on the origin of its page, `pageOrigin`, the Tile API
    // reached at that origin and `tilesBaseUrl` joined where the address is a
    // path, which names no place where there is no page; an address told on
    // that origin is read relative to it, the origin taken off.
    final base = textOf(input['tilesBaseUrl']);
    final relative = !RegExp('^[A-Za-z][A-Za-z0-9+.-]*:').hasMatch(base);
    final page = switch (input['pageOrigin']) {
      null => relative ? _anyPageOrigin : null,
      final Object origin => textOf(origin),
    };
    final tiles = relative ? '$page$base' : base;
    // A renderer's request whose credential could not be read never left:
    // the read threw what [unreadable] holds.
    final isUnreadable = switch (failure['credential']) {
      null => false,
      'unreadable' => true,
      final other => fail('no credential reads `$other`'),
    };
    final again = switch (failure['again']) {
      null => null,
      final Object written => _sentUnderOf(written),
    };
    final map = MapEngine(
      mapClient(
        httpClient: _answering(status),
        baseUrls: BaseUrls(tiles: Uri.parse(tiles)),
      ),
      geolocation: const InertGeolocation(),
    );
    final surface = ScriptedMapSurface(map);
    final events = await told(map, () async {
      switch (textOf(failure['request'])) {
        case 'manifest':
          try {
            await map.setTerrain();
          } on Object {
            // The client's failure is what the map tells, read here.
          }
        case 'renderer':
          surface.failRequest(
            url: failure['url'] as String?,
            status: status,
            superseded:
                _sentUnderOf(failure['sentUnder']) == SentUnder.superseded,
            cause: isUnreadable ? _unreadable : null,
          );
          // The style refused under a credential the client no longer sends
          // is asked for again, once.
          if (again != null) {
            surface.failRequest(
              url: failure['url'] as String?,
              status: status,
              superseded: again == SentUnder.superseded,
            );
          }
        case final other:
          fail('no request is called `$other`');
      }
    });
    map.close();
    expectAgrees(_toldOf(events, page), c.expect);
    // A renderer's request the hook hears, at an address and with a status
    // it reports, is played through the live renderer too, which reads the
    // credential its request left under itself and runs its own waits out.
    if (textOf(failure['request']) == 'renderer' &&
        failure['url'] is String &&
        (written == null || status != null)) {
      final played = playThroughRenderer(
        Mountaya(
          credential: isUnreadable
              ? Credential.share(
                  token: 'share_abc',
                  cookies: (_) => throw _unreadable,
                )
              : Credential.publishable(
                  key: 'pk_test_abc',
                  sessionToken: const SessionToken.value('sess_abc'),
                ),
          baseUrls: BaseUrls(tiles: Uri.parse(tiles)),
          httpClient: _answering(status),
        ),
        url: failure['url'] as String,
        status: status,
        sentUnder: _sentUnderOf(failure['sentUnder']),
        again: again,
      );
      for (final event in played) {
        if (event case MapEventFailure(:final cause?)) {
          expect(
            cause,
            same(_unreadable),
            reason: 'an error carries what the read threw',
          );
        }
      }
      expectAgrees(
        _toldOf(played, page),
        c.expect,
        reason: 'played through the renderer',
      );
    }
  }, timeout: const Timeout.factor(4));

  conformance('map.events.access-standing', (c) async {
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    final restorations = <int>[];
    var played = 0;
    final listening = map.events().listen((event) {
      if (event is MapEventAccessRestored) restorations.add(played);
    });
    addTearDown(listening.cancel);
    final answers = <Object?>[];
    for (final written in listOf(c.inputMap['steps'])) {
      final step = objectOf(written);
      if (step['held'] != null) surface.heldSources = textsOf(step['held']);
      final before = restorations.length;
      switch (textOf(step['step'])) {
        case 'refused':
          surface.failRequest(
            url: 'https://tiles.test/refused',
            // A step stating no status is refused with a 403.
            status: switch (step['status'] ?? 403) {
              final int status => status,
              final other => fail('$other is not a status'),
            },
            source: step['source'] as String?,
            superseded: _sentUnderOf(step['sentUnder']) == SentUnder.superseded,
          );
        case 'tile':
          surface.loadTile(textOf(step['source']));
        case 'style':
          surface.loadStyle();
        case 'givenBack':
          // A switch whose style did not arrive gives the map back the base
          // map it showed, which the renderer loads anew.
          map.setStyle(_switchedTo);
          surface
            ..failStyle()
            ..loadStyle();
        case final other:
          fail('no step is called `$other`');
      }
      await pumpEventQueue();
      played += 1;
      answers.add({
        'restored': restorations.length > before,
        'standing': map.state.isAccessRequired,
      });
    }
    map.close();
    expectAgrees(answers, c.expect);
  });
}

/// The style a base-map switch asks for that does not arrive, which a
/// `givenBack` step plays.
final Uri _switchedTo = Uri.parse(
  'https://tiles.test/v1/styles/satellite/style.json',
);

/// The credential a renderer's request left under as [written] names it,
/// `sentUnder` or `again`: `superseded`, one the client no longer sends, or
/// `current`, which a request stating none left with too.
SentUnder _sentUnderOf(Object? written) => switch (written ?? 'current') {
  'current' => SentUnder.current,
  'superseded' => SentUnder.superseded,
  final other => fail('no credential is sent under as `$other`'),
};

/// What a read of the client's credential throws, in a case whose request's
/// credential cannot be read.
final StateError _unreadable = StateError('the cookie jar is locked');

/// What [events] told of a failure, as the fixture writes it: the refusal
/// told, its address read on [page] relative to it, and whether an error was.
Map<String, Object?> _toldOf(List<MapEvent> events, String? page) {
  Object? refused;
  var error = false;
  for (final event in events) {
    switch (event) {
      case MapEventAccessRefused(:final status, :final url):
        if (refused != null) fail('two refusals were told');
        refused = {
          'status': status,
          'url': page != null && url.startsWith(page)
              ? url.substring(page.length)
              : url,
        };
      case MapEventFailure():
        error = true;
      default:
        fail('a failure told $event');
    }
  }
  return {'accessRefused': refused, 'error': error};
}

/// An exchange answering every request with [status] and an error envelope,
/// or failing with no answer where it is `null`.
http.Client _answering(int? status) => status == null
    ? MockClient((request) async => throw http.ClientException('no answer'))
    : MockClient(
        (request) async => http.Response(
          errorBody('FORBIDDEN'),
          status,
          headers: const {'content-type': 'application/json'},
        ),
      );

/// Every status from 100 to 599 the engine tells, failing a renderer's
/// request, as a refusal of access.
Future<List<int>> _refusingStatuses() async {
  final statuses = <int>[];
  for (var status = 100; status < 600; status += 1) {
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final surface = ScriptedMapSurface(map);
    final events = await told(
      map,
      () => surface.failRequest(url: 'https://tiles.test/x', status: status),
    );
    map.close();
    if (events.firstOrNull is MapEventAccessRefused) statuses.add(status);
  }
  return statuses;
}

/// The path a refusal of the layers catalogue is told at, past the Tile
/// API's address.
Future<String> _manifestPath() async {
  const base = 'https://tiles.test';
  final map = MapEngine(
    mapClient(
      httpClient: _answering(403),
      baseUrls: BaseUrls(tiles: Uri.parse(base)),
    ),
    geolocation: const InertGeolocation(),
  );
  final events = await told(map, () async {
    try {
      await map.setTerrain();
    } on Object {
      // The refusal is what the map tells, read here.
    }
  });
  map.close();
  final refusal = events.firstOrNull;
  if (refusal is! MapEventAccessRefused || !refusal.url.startsWith(base)) {
    fail('a refused catalogue told $events');
  }
  return refusal.url.substring(base.length);
}
