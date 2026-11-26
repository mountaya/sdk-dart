import 'dart:math' as math;
import 'dart:typed_data';

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

double _number(Object? json) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('expected a number, found $json'),
};

int _whole(Object? json) => switch (json) {
  final int value => value,
  _ => fail('expected a whole number, found $json'),
};

List<Object?> _list(Object? json, String what) => switch (json) {
  final List<Object?> list => list,
  _ => fail('`$what` is no list: $json'),
};

Map<String, Object?> _object(Object? json, String what) => switch (json) {
  final Map<String, Object?> object => object,
  _ => fail('`$what` is no object: $json'),
};

/// The source a case states: its `encoding`, `tileSize` and `zoom`.
ElevationSource _source(Object? json) {
  final source = _object(json, 'source');
  return ElevationSource(
    encoding: switch (source['encoding']) {
      null => null,
      final String encoding => ElevationEncoding(encoding),
      final other => fail('`encoding` is no text: $other'),
    },
    tileSize: _whole(source['tileSize']),
    zoom: _whole(source['zoom']),
  );
}

/// A tile's `pixels`, rows from the north, each `[R, G, B]`, as the RGBA
/// bytes a platform's image codec writes, every pixel opaque.
Uint8List _rgba(Object? json) {
  final bytes = <int>[];
  for (final row in _list(json, 'pixels')) {
    for (final pixel in _list(row, 'a row of pixels')) {
      final channels = _list(pixel, 'a pixel');
      bytes
        ..addAll([for (final channel in channels) _whole(channel)])
        ..add(255);
    }
  }
  return Uint8List.fromList(bytes);
}

Map<String, Object?> _tile(ElevationTile tile) => {
  'x': tile.x,
  'y': tile.y,
  'z': tile.z,
};

Map<String, Object?>? _terrain(TerrainReading? terrain) => terrain == null
    ? null
    : {
        'aspect': terrain.aspect,
        'elevation': terrain.elevation,
        'slope': terrain.slope,
      };

void main() {
  conformance('geo.terrain.slope-aspect', (c) {
    final constants = c.fixture.constants ?? const <String, Object?>{};
    expect(constants.keys.toSet(), {
      'metersPerDegreeMeanSphere',
      'degreesPerTurn',
    }, reason: 'the constants the fixture declares');
    // One value two fixtures declare, written with the same digits in both,
    // so it is held exactly.
    expect(
      metersPerDegreeMeanSphere,
      constants['metersPerDegreeMeanSphere'],
      reason: 'the constant metersPerDegreeMeanSphere',
    );
    // A turn, read back as two pi radians in degrees.
    expectAgrees(
      convertAngle(2 * math.pi, AngleUnit.radian, AngleUnit.degree),
      constants['degreesPerTurn'],
      tolerance: c.fixture.tolerance,
    );
    final sides = c.inputMap['neighbours'];
    if (sides is! Map<String, Object?>) fail('`neighbours` is no object');
    final answer = slopeAspectFromNeighbours(
      TerrainNeighbours(
        north: _number(sides['north']),
        south: _number(sides['south']),
        east: _number(sides['east']),
        west: _number(sides['west']),
      ),
      _number(c.inputMap['latitude']),
      _number(c.inputMap['spacingDegrees']),
    );
    expectAgrees(
      {'aspect': answer.aspect, 'slope': answer.slope},
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.terrain.aspect-cardinal', (c) {
    final constants = c.fixture.constants ?? const <String, Object?>{};
    expectAgrees({
      'cardinals': [for (final cardinal in AspectCardinal.values) cardinal.id],
      'sectorDegrees': aspectSectorDegrees,
    }, constants);
    expectAgrees(aspectCardinal(_number(c.inputMap['degrees']))?.id, c.expect);
  });

  conformance('geo.terrain.elevation-decode', (c) {
    expectAgrees({
      'defaultEncoding': ElevationEncoding.mapbox.id,
      'encodings': [
        ElevationEncoding.mapbox.id,
        ElevationEncoding.terrarium.id,
      ],
    }, c.fixture.constants);
    final input = c.inputMap;
    final encoding = switch (input['encoding']) {
      null => null,
      final String encoding => ElevationEncoding(encoding),
      final other => fail('`encoding` is no text: $other'),
    };
    expectAgrees(
      decodeElevation([
        for (final channel in _list(input['pixel'], 'pixel')) _whole(channel),
      ], encoding: encoding),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.terrain.elevation-sample', (c) {
    expectAgrees({
      'metersPerDegreeMeanSphere': metersPerDegreeMeanSphere,
      'neighbourDegrees': elevationNeighbourDegrees,
    }, c.fixture.constants);
    final input = c.inputMap;
    final position = [
      for (final value in _list(input['position'], 'position')) _number(value),
    ];
    final source = _source(input['source']);
    final tiles = {
      for (final tile in _list(input['tiles'], 'tiles'))
        ElevationTile(
          z: _whole(_object(tile, 'a tile')['z']),
          x: _whole(_object(tile, 'a tile')['x']),
          y: _whole(_object(tile, 'a tile')['y']),
        ): _rgba(
          _object(tile, 'a tile')['pixels'],
        ),
    };
    expectAgrees(
      {
        'reads': [
          for (final tile in elevationTilesAt(position, source)) _tile(tile),
        ],
        'terrain': _terrain(terrainFromElevationTiles(position, source, tiles)),
      },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}
