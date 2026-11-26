import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

double _number(Object? json) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('expected a number, found $json'),
};

List<double> _position(Object? json) => switch (json) {
  final List<Object?> values => [for (final value in values) _number(value)],
  _ => fail('expected a position, found $json'),
};

void main() {
  conformance('geo.corridor.distance-to-segment', (c) {
    if (c.fixture.constants != null) fail('the fixture declares constants');
    expectAgrees(
      distanceToSegment(
        _position(c.inputMap['point']),
        _position(c.inputMap['start']),
        _position(c.inputMap['end']),
      ),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.corridor.meters-to-route', (c) {
    // One value two fixtures declare, written with the same digits in both,
    // so it is held exactly.
    expect(
      metersPerDegreeMeanSphere,
      c.fixture.constants?['metersPerDegreeMeanSphere'],
      reason: 'the constant metersPerDegreeMeanSphere',
    );
    final lines = [
      for (final line in c.inputMap['lines'] as List<Object?>)
        switch (GeoJsonGeometry.fromJson(line)) {
          final GeoJsonLineString string => string,
          final other => fail('a line is a ${other.type}, not a LineString'),
        },
    ];
    final distance = metersToRoute(_position(c.inputMap['point']), lines);
    expectAgrees(
      distance == double.infinity ? null : distance,
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}
