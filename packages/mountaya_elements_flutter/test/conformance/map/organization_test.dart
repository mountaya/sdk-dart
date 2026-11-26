/// The map's read of its organization and its readout, run through the
/// published libraries and the read the maps of a process share.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.organization.read', (c) {
    expect(c.fixture.constants, isNull);
    // The script is played on a virtual clock, each step's reads and answers
    // settled before the next. A read past the transport's own budget is
    // played as the budget it reaches: the clock moves past it.
    // The maps of a process share one read per key, so each case reads
    // through an origin of its own, as a fresh process would read.
    final origin = Uri.parse('https://api-${++_cases}.test');
    fakeAsync((async) {
      final held = Held();
      final maps = <MapEngine>[];
      final loads = <Object?>[];
      for (final written in listOf(c.inputMap['steps'])) {
        final step = objectOf(written);
        switch (textOf(step['step'])) {
          case 'map':
            final key = step['key'] as String?;
            maps.add(
              MapEngine(
                _client(key, held, origin),
                geolocation: const InertGeolocation(),
              ),
            );
          case 'load':
            final index = loads.length;
            loads.add(null);
            unawaited(
              maps[numberOf(step['map']).toInt()].loadOrganization().then<void>(
                // A client holding no publishable key reads nothing: its
                // load answers null, the fixture's `no-key`.
                (organization) => loads[index] = organization == null
                    ? 'no-key'
                    : _readOf(organization),
                onError: (Object error) => loads[index] = switch (error) {
                  MapException(:final kind) => kind.id,
                  _ => 'failed',
                },
              ),
            );
          case 'answer':
            final read = numberOf(step['read']).toInt();
            held.answer(
              read,
              envelope(
                _organizationJson(read, whiteLabel: step['whiteLabel'] == true),
              ),
            );
          case 'fail':
            held.refuse(numberOf(step['read']).toInt());
          case 'timeout':
            async.elapse(const Duration(seconds: 36));
          case 'close':
            maps[numberOf(step['map']).toInt()].close();
          case final other:
            fail('no step is called `$other`');
        }
        async.flushMicrotasks();
      }
      final reads = [
        for (final read in held.reads)
          jsonDecode((read.request as http.Request).body),
      ];
      final holding = [for (final map in maps) _readOf(map.organization)];
      final outcomes = [...loads];
      held.release();
      async.flushMicrotasks();
      for (final map in maps) {
        map.close();
      }
      expectAgrees({
        'held': holding,
        'loads': outcomes,
        'reads': reads,
      }, c.expect);
    });
  });

  conformance('map.readout.open', (c) {
    expectAgrees({'detailZoom': readoutDetailZoom}, c.fixture.constants);
    final input = c.inputMap;
    final source = objectOf(input['source']);
    fakeAsync((async) {
      final tiles = _ElevationExchange(
        tileSize: numberOf(source['tileSize']).toInt(),
        tileJson: {
          'encoding': source['encoding'],
          'maxzoom': source['zoom'],
          'tilejson': '3.0.0',
          'tiles': ['https://tiles.test/v1/elevation/{z}/{x}/{y}'],
        },
      );
      // The catalogue names its elevation source on the client's Tile API,
      // as the Tile API names it, and the source's TileJSON states the tile
      // template the reads go to.
      final map = MapEngine(
        mapClient(
          httpClient: tiles,
          baseUrls: BaseUrls(tiles: Uri.parse('https://tiles.test')),
        ),
        geolocation: const InertGeolocation(),
      );
      ScriptedMapSurface(map);
      map.isReadoutOn = input['readout'] != false;
      var pressed = false;
      final listening = map.events().listen((event) {
        if (event is MapEventLongTap) pressed = true;
      });
      for (final written in listOf(input['steps'])) {
        final step = objectOf(written);
        switch (textOf(step['step'])) {
          case 'press':
            final position = [
              for (final value in listOf(step['position']))
                numberOf(value).toDouble(),
            ];
            final zoom = numberOf(step['zoom']).toDouble();
            final camera = map.state.camera;
            if (camera.zoom != zoom) {
              map.cameraMoved(
                CameraPose(
                  center: camera.center,
                  zoom: zoom,
                  pitch: camera.pitch,
                  bearing: camera.bearing,
                ),
              );
            }
            pressed = false;
            map.longTapped(position, position);
            async.flushMicrotasks();
            // The press is told to the map's listeners whether or not a
            // readout opens (`map.events.pointer`).
            expect(pressed, isTrue, reason: 'the press was told');
          case 'answer':
            tiles.answer(numberOf(step['read']).toInt(), _rgba(step['pixels']));
          case 'fail':
            tiles.refuse(numberOf(step['read']).toInt());
          case 'move':
            final camera = map.state.camera;
            map.cameraMoved(
              CameraPose(
                center: [camera.center[0] + 0.01, camera.center[1]],
                zoom: camera.zoom,
                pitch: camera.pitch,
                bearing: camera.bearing,
              ),
            );
          case 'tap':
            final position = map.state.readout?.position ?? const [0.0, 0.0];
            map.tapped(position, position);
          case final other:
            fail('no step is called `$other`');
        }
        async.flushMicrotasks();
      }
      final open = map.state.readout;
      final terrain = open?.terrain;
      final reads = [
        for (final read in tiles.tileReads)
          switch (read.request.url.pathSegments.reversed.take(3).toList()) {
            [final y, final x, final z] => {
              'x': int.parse(x),
              'y': int.parse(y),
              'z': int.parse(z),
            },
            _ => fail('`${read.request.url}` is no tile'),
          },
      ];
      tiles.release();
      async.flushMicrotasks();
      unawaited(listening.cancel());
      map.close();
      async.flushMicrotasks();
      expectAgrees(
        {
          'open': open == null
              ? null
              : {
                  'position': open.position,
                  'terrain': terrain == null
                      ? null
                      : {
                          'aspect': terrain.aspect,
                          'elevation': terrain.elevation,
                          'slope': terrain.slope,
                        },
                },
          'reads': reads,
        },
        c.expect,
        tolerance: c.fixture.tolerance,
      );
    });
  });
}

/// How many cases of the organization's read were played.
int _cases = 0;

/// A client holding the publishable key [key], or a share token where it is
/// `null`, sending through [exchange] to the Map Studio API at [origin],
/// repeating nothing.
Mountaya _client(String? key, http.Client exchange, Uri origin) => Mountaya(
  credential: key == null
      ? Credential.share(token: 'share_abc')
      : Credential.publishable(key: key),
  baseUrls: BaseUrls(rest: origin),
  retry: const RetryPolicy(maxRetries: 0),
  httpClient: exchange,
);

/// The read whose organization [organization] is, by the id it carries, or
/// `null` for none.
int? _readOf(rest_schema.Organization? organization) {
  final id = organization?.id;
  if (id == null) return null;
  return int.parse(id.substring('read-'.length));
}

/// The organization the read [read] answers, holding [whiteLabel].
Map<String, Object?> _organizationJson(int read, {required bool whiteLabel}) =>
    {
      'awaiting_agreement': false,
      'created_at': '2026-03-14T09:26:53Z',
      'etag': 'organization-$read',
      'id': 'read-$read',
      'name': 'Refuges du Mont-Blanc',
      'settings': {
        'default_props': {
          'preferred_language': 'en',
          'preferred_theme': 'light',
          'preferred_unit_length': 'metric',
          'preferred_unit_pace': 'per-time',
          'preferred_unit_slope': 'degrees',
          'preferred_unit_temperature': 'celsius',
          'segments_color': '#bc4a51',
          'terrain': '',
          'terrain_variant': 'light',
          'with_access_restrictions': true,
          'with_collection_itineraries': true,
          'with_collection_zones': true,
          'with_directions_control': false,
          'with_download_control': false,
          'with_navigation_control': true,
          'with_overlays': <Object?>[],
          'with_overlays_control': false,
          'with_preferences_control': true,
          'with_profile_analysis': true,
          'with_profile_characteristics': true,
          'with_profile_elevation': true,
          'with_profile_pace_control': true,
          'with_streetview_control': false,
          'with_terrains': <Object?>[],
        },
        'etag': 'settings-$read',
        'safety_rules': {
          'boundaries': <Object?>[],
          'domains': <Object?>[],
          'require_session_token': false,
          'with_collection_itineraries': true,
          'with_collection_zones': true,
          'with_overlays': <Object?>[],
          'with_overlays_control': true,
          'with_profile_analysis': true,
          'with_profile_elevation': true,
          'zoom_max': 22,
          'zoom_min': 0,
        },
        'theme': {
          'colors': {
            'ui': [
              '#ecefff',
              '#d5dafb',
              '#a9b1f1',
              '#7a87e9',
              '#5362e1',
              '#3a4bdd',
              '#2c40dc',
              '#1f32c4',
              '#182cb0',
              '#0a259c',
            ],
          },
        },
      },
      'updated_at': '2026-03-14T09:26:53Z',
      'white_label': whiteLabel,
    };

/// A tile's `pixels`, rows from the north, each `[R, G, B]`, as the RGBA
/// bytes the scripted surface reads as the image's pixels, every pixel
/// opaque.
Uint8List _rgba(Object? json) => Uint8List.fromList([
  for (final row in listOf(json))
    for (final pixel in listOf(row)) ...[
      for (final channel in listOf(pixel)) numberOf(channel).toInt(),
      255,
    ],
]);

/// An exchange that answers the layers catalogue and the elevation TileJSON
/// at once, and holds each elevation tile read until a step answers it, in
/// the order the reads were sent.
final class _ElevationExchange extends http.BaseClient {
  _ElevationExchange({required this.tileSize, required this.tileJson});

  final int tileSize;
  final Map<String, Object?> tileJson;
  final Held _tiles = Held();

  /// Every elevation tile read, in order.
  List<HeldRead> get tileReads => _tiles.reads;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final path = request.url.path;
    // The TileJSON at the address the catalogue names, `catalogueJson`'s.
    if (path == '/elevation.json') {
      return Future.value(jsonResponse(200, jsonEncode(tileJson)));
    }
    if (path.contains('/v1/elevation/')) return _tiles.send(request);
    final catalogue = catalogueJson();
    final elevation = objectOf(catalogue['elevation']);
    elevation['tile_size'] = tileSize;
    return Future.value(jsonResponse(200, envelope(catalogue)));
  }

  /// Lets the tile read [index] answer [pixels].
  ///
  /// The map withdraws the read of a readout it closed or replaced, so the
  /// answer to a read withdrawn lands nowhere by construction, and nothing is
  /// answered.
  void answer(int index, Uint8List pixels) {
    if (_withdrawn(index)) return;
    _tiles.answerBytes(index, pixels);
  }

  /// Lets the tile read [index] fail, where the map did not withdraw it.
  void refuse(int index) {
    if (_withdrawn(index)) return;
    _tiles.refuse(index);
  }

  bool _withdrawn(int index) =>
      index >= 0 && index < tileReads.length && tileReads[index].cancelled;

  /// Fails every tile read still held.
  void release() => _tiles.release();
}
