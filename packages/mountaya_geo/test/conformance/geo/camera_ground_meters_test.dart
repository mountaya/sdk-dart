/// `geo.camera.ground-meters` is an `api: false` capability: `groundMeters` is Geo's own, published
/// by no library (SPEC.md section 7), so its runner reads it from `lib/src/` in a file of its own,
/// and every `api: true` runner of the camera reads the public libraries alone.
library;

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_geo/src/camera/rules/ground_meters.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

double _number(Object? json) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('expected a number, found $json'),
};

List<Object?> _list(Object? json) => switch (json) {
  final List<Object?> values => values,
  _ => fail('expected a list, found $json'),
};

List<List<double>> _positions(Object? json) => [
  for (final item in _list(json))
    [for (final value in _list(item)) _number(value)],
];

void main() {
  conformance('geo.camera.ground-meters', (c) {
    expect(c.fixture.constants ?? const <String, Object?>{}, isEmpty);
    final input = c.inputMap;
    // A jump the fixture writes at no whole number is no vertex index, so it
    // is kept out of the route, as the rule keeps a jump with no leg.
    final jumps = <int>[
      for (final jump in _list(input['jumps'] ?? const <Object?>[]))
        if (_number(jump) == _number(jump).truncateToDouble())
          _number(jump).toInt(),
    ];
    expectAgrees(
      groundMeters(
        RouteGeometry(line: _positions(input['line']), jumps: jumps),
      ),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}
