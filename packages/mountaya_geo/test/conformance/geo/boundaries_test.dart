import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

double _number(Object? json) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('expected a number, found $json'),
};

List<double> _numbers(Object? json) => switch (json) {
  final List<Object?> values => [for (final value in values) _number(value)],
  _ => fail('expected a list of numbers, found $json'),
};

void main() {
  conformance('geo.boundaries.select', (c) {
    if (c.fixture.constants != null) fail('the fixture declares constants');
    final boundaries = [
      for (final item in c.inputMap['boundaries'] as List<Object?>)
        switch (item) {
          {'name': final String name, 'bbox': final Object? bbox} =>
            rest_schema.Boundaries(name: name, bbox: _numbers(bbox)),
          _ => fail('a boundary is no name and box: $item'),
        },
    ];
    final lock = selectBoundary(boundaries, _numbers(c.inputMap['center']));
    expectAgrees(lock?.name, c.expect);
  });
}
