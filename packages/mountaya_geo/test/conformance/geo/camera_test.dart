import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

double _number(Object? json) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('expected a number, found $json'),
};

double? _numberOrNull(Object? json) => json == null ? null : _number(json);

List<double> _numbers(Object? json) => switch (json) {
  final List<Object?> values => [for (final value in values) _number(value)],
  _ => fail('expected a list of numbers, found $json'),
};

List<Object?> _list(Object? json) => switch (json) {
  final List<Object?> values => values,
  _ => fail('expected a list, found $json'),
};

Map<String, Object?> _map(Object? json) => switch (json) {
  final Map<String, Object?> map => map,
  _ => fail('expected an object, found $json'),
};

String _text(Object? json) => switch (json) {
  final String text => text,
  _ => fail('expected a string, found $json'),
};

List<List<double>> _positions(Object? json) => [
  for (final item in _list(json)) _numbers(item),
];

PixelPadding _padding(Object? json) => switch (json) {
  null => const PixelPadding.all(0),
  final num all => PixelPadding.all(all.toDouble()),
  final Map<String, Object?> edges => PixelPadding(
    top: _number(edges['top']),
    right: _number(edges['right']),
    bottom: _number(edges['bottom']),
    left: _number(edges['left']),
  ),
  _ => fail('the padding is neither a number nor one per edge: $json'),
};

int _vertexIndex(Object? json) {
  final value = _number(json);
  final index = value.toInt();
  if (index.toDouble() != value) fail('the jump $value is no vertex index');
  return index;
}

/// Holds every constant the case's fixture declares to the value the rule
/// states for it, within the fixture's tolerance; [unstated] names the ones
/// no rule here states, and [values] the ones that are no single number.
void _holdConstants(
  FixtureCase c,
  Map<String, double> rules, {
  Set<String> unstated = const {},
  Map<String, Object?> values = const {},
}) {
  final declared = c.fixture.constants ?? const <String, Object?>{};
  for (final MapEntry(:key, :value) in declared.entries) {
    if (unstated.contains(key)) continue;
    if (values.containsKey(key)) {
      expectAgrees(values[key], value, reason: 'the constant $key');
      continue;
    }
    final rule = rules[key];
    if (rule == null) fail('the fixture declares $key, which no rule states');
    expectAgrees(
      rule,
      value,
      tolerance: c.fixture.tolerance,
      reason: 'the constant $key',
    );
  }
  final undeclared = {
    ...rules.keys,
    ...values.keys,
    ...unstated,
  }.difference(declared.keys.toSet());
  if (undeclared.isNotEmpty) {
    fail('the fixture no longer declares ${undeclared.join(', ')}');
  }
}

/// What a `geo.camera.route-geometry` case asks for, read off the `measure`
/// its input names: `length` or `cumulative` along its `line`, the `bearing`
/// from `a` to `b`, or the `position` `meters` along its `line`.
Object? _routeMeasurement(Map<String, Object?> input) =>
    switch (_text(input['measure'])) {
      'length' => routeLengthMeters(_positions(input['line'])),
      'cumulative' => cumulativeMeters(_positions(input['line'])),
      'bearing' => bearingDegrees(_numbers(input['a']), _numbers(input['b'])),
      'position' => positionAtMeters(
        _positions(input['line']),
        _number(input['meters']),
      ),
      final measure => fail('`$measure` is no measure of a route'),
    };

void main() {
  conformance('geo.camera.zoom-bounds', (c) {
    final narrow = effectiveZoomBounds(22, 22);
    _holdConstants(c, {
      'effectiveMinZoomFloor': effectiveZoomBounds(0, 18).minZoom,
      'effectiveZoomMinSpan': narrow.maxZoom - narrow.minZoom,
      'webMercatorMaxLatitude': webMercatorMaxLatitude,
      'zoomBuffer': 18 - effectiveZoomBounds(6, 18).maxZoom,
    });
    final bounds = effectiveZoomBounds(
      _number(c.inputMap['zoomMin']),
      _number(c.inputMap['zoomMax']),
    );
    expectAgrees(
      {'maxZoom': bounds.maxZoom, 'minZoom': bounds.minZoom},
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.camera.max-bounds-longitudes', (c) {
    _holdConstants(c, {
      'degreesPerTurn': 365 - maxBoundsLongitudes(365, 367)[0],
      'worldLockHalfSpanDegrees': maxBoundsLongitudes(-180, 180)[1],
    });
    expectAgrees(
      maxBoundsLongitudes(
        _number(c.inputMap['west']),
        _number(c.inputMap['east']),
      ),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.camera.max-bounds-refusal', (c) {
    _holdConstants(c, const {});
    expectAgrees(refusesMaxBounds(_numbers(c.inputMap['edges'])), c.expect);
  });

  conformance('geo.camera.zoom-altitude', (c) {
    // Geo keeps the factor, the ceiling and the floor to itself, so each is
    // read off the published conversions: the altitude a pixel's ground makes
    // on a canvas one pixel tall, and the zooms a camera far too low and far
    // too high are held to.
    _holdConstants(c, {
      'defaultViewportHeightPx':
          zoomToAltitude(0, 0) / zoomToAltitude(0, 0, viewportHeightPixels: 1),
      'fieldOfViewFactor':
          zoomToAltitude(0, 0, viewportHeightPixels: 1) /
          groundMetersPerPixel(0, 0),
      'zoomCeiling': altitudeToZoom(1e-3, 0),
      'zoomFloor': altitudeToZoom(1e12, 0),
    });
    final input = c.inputMap;
    final latitude = _number(input['latitude']);
    final Object? answer;
    if (input.containsKey('zoom')) {
      final zoom = _number(input['zoom']);
      answer = {
        'altitudeMeters': zoomToAltitude(zoom, latitude),
        'groundMetersPerPixel': groundMetersPerPixel(zoom, latitude),
      };
    } else {
      answer = altitudeToZoom(_number(input['altitudeMeters']), latitude);
    }
    expectAgrees(answer, c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.camera.pixel-padding', (c) {
    _holdConstants(c, {
      'tileSizePx': webMercatorTileSizePixels,
      'webMercatorCircumferenceMeters':
          groundMetersPerPixel(0, 0) * webMercatorTileSizePixels,
      'webMercatorMaxLatitude': webMercatorMaxLatitude,
    });
    final input = c.inputMap;
    expectAgrees(
      boundsWithPixelPadding(
        _numbers(input['bounds']),
        _padding(input['padding']),
        _number(input['zoom']),
        _number(input['centerLatitude']),
      ),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.camera.bounds-of', (c) {
    _holdConstants(c, const {});
    final geometries = [
      for (final item in _list(c.inputMap['geometries']))
        GeoJsonGeometry.fromJson(item),
    ];
    expectAgrees(
      boundsOf(geometries),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.camera.normalize-bounding-box', (c) {
    _holdConstants(c, {
      'webMercatorMaxLatitude': normalizeBoundingBox([0, -90, 1, 90])[3],
    });
    expectAgrees(
      normalizeBoundingBox(_numbers(c.inputMap['bounds'])),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.camera.route-geometry', (c) {
    _holdConstants(c, const {});
    expectAgrees(
      _routeMeasurement(c.inputMap),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.camera.itinerary-route', (c) {
    _holdConstants(c, const {});
    final input = c.inputMap;
    final segments = [
      for (final item in _list(input['segments']))
        _segment(
          id: _text(_map(item)['id']),
          position: _number(_map(item)['position']).toInt(),
          geojson: _map(item)['geojson'],
        ),
    ];
    final segmentId = input['segmentId'];
    final route = itineraryRoute(
      segments,
      segmentId: segmentId == null ? null : _text(segmentId),
    );
    expectAgrees(
      route == null
          ? null
          : {
              'line': route.line,
              if (route.elevations.isNotEmpty) 'elevations': route.elevations,
              if (route.jumps.isNotEmpty) 'jumps': route.jumps,
            },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.camera.route-content', (c) {
    _holdConstants(c, const {});
    RouteGeometry route(String key) {
      final written = _map(c.inputMap[key]);
      return RouteGeometry(
        line: _positions(written['line']),
        elevations: written.containsKey('elevations')
            ? _numbers(written['elevations'])
            : const [],
        jumps: written.containsKey('jumps')
            ? [for (final jump in _list(written['jumps'])) _vertexIndex(jump)]
            : const [],
      );
    }

    final a = route('a');
    final b = route('b');
    expectAgrees(a == b, c.expect);
    if (a == b) expect(a.hashCode, b.hashCode);
  });

  conformance('geo.camera.swept-viewports', (c) {
    _holdConstants(c, const {});
    List<CameraPose> poses(String key) => [
      for (final item in _list(c.inputMap[key]))
        CameraPose(
          center: _numbers(_map(item)['center']),
          zoom: _number(_map(item)['zoom']),
          pitch: _number(_map(item)['pitch']),
          bearing: _number(_map(item)['bearing']),
        ),
    ];
    expectAgrees(
      capturesSweptViewports(poses('swept'), poses('captured')),
      c.expect,
    );
  });

  conformance('geo.camera.fit', (c) {
    _holdConstants(c, {'tileSizePx': webMercatorTileSizePixels});
    final input = c.inputMap;
    final window = _map(input['window']);
    final camera = cameraForBounds(
      _numbers(input['bounds']),
      _numbers(input['canvas']),
      ZoomBounds(
        minZoom: _number(window['min']),
        maxZoom: _number(window['max']),
      ),
      padding: _padding(input['padding']),
      maxZoom: _numberOrNull(input['maxZoom']),
    );
    expectAgrees(
      camera == null
          ? null
          : {'bearing': 0, 'center': camera.center, 'zoom': camera.zoom},
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.camera.content-bounds', (c) {
    _holdConstants(c, const {});
    final input = c.inputMap;
    final List<double>? box;
    if (input['itinerary'] case final Object itinerary) {
      final segments = _list(_map(itinerary)['segments']);
      box = itineraryBounds([
        for (var i = 0; i < segments.length; i++)
          _segment(
            id: 'segment-$i',
            position: i,
            geojson: _map(segments[i])['geojson'],
          ),
      ]);
    } else {
      final bbox = _map(input['collection'])['bbox'];
      box = specificationBounds(bbox == null ? null : _numbers(bbox));
    }
    expectAgrees(box, c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.camera.zoom-limit-reached', (c) {
    _holdConstants(
      c,
      const {},
      values: {
        'disabledControls': {
          for (final end in ZoomWindowEnd.values)
            end.id: [for (final step in zoomControlsDisabled(end)) step.id],
        },
      },
    );
    final window = _map(c.inputMap['window']);
    final reached = zoomLimitReached(
      _number(c.inputMap['zoom']),
      ZoomBounds(
        minZoom: _number(window['min']),
        maxZoom: _number(window['max']),
      ),
    );
    expectAgrees(reached.id, c.expect);
  });

  conformance('geo.camera.zoom-into-range', (c) {
    _holdConstants(c, const {});
    final window = _map(c.inputMap['window']);
    expectAgrees(
      zoomIntoRange(
        _number(c.inputMap['zoom']),
        ZoomBounds(
          minZoom: _number(window['minzoom']),
          maxZoom: _number(window['maxzoom']),
        ),
      ),
      c.expect,
    );
  });

  conformance('geo.camera.accuracy-bounds', (c) {
    _holdConstants(c, {
      'circumferenceMeters': webMercatorCircumferenceMeters,
      'maxZoom': locateMaxZoom,
    });
    expectAgrees(
      accuracyBounds(
        _numbers(c.inputMap['center']),
        _number(c.inputMap['radiusMeters']),
      ),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}

/// An itinerary segment as the REST API writes it, holding the members the
/// camera's rules read and a placeholder for every other the type requires:
/// the `linestring` mode, revision 1, created at the epoch by `user`.
rest_schema.ItinerarySegment _segment({
  required String id,
  required int position,
  required Object? geojson,
}) => rest_schema.ItinerarySegment.fromJson({
  'created_at': '1970-01-01T00:00:00Z',
  'created_by': {'id': 'user'},
  'id': id,
  'itinerary_id': 'itinerary',
  'mode': 'linestring',
  'name': id,
  'position': position,
  'revision': 1,
  'geojson': geojson,
});
