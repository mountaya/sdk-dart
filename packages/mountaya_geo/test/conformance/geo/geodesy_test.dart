import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

List<double> _position(Object? json) => [
  for (final value in json as List<Object?>) (value as num).toDouble(),
];

void main() {
  conformance('geo.geodesy.haversine', (c) {
    expectAgrees(
      haversineMeters(_position(c.inputMap['a']), _position(c.inputMap['b'])),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}
