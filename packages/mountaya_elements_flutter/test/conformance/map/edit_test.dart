import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/edit/contracts/screen_projection.dart';
import 'package:mountaya_elements_flutter/src/edit/rules/snap_to_active_segments.dart';
import 'package:mountaya_tool/conformance.dart';

import 'rule_fixtures.dart';

/// The projection the fixture states: the identity, one degree one pixel.
final ScreenProjection _identity = ScreenProjection(
  point: (position) => position,
  position: (point) => point,
);

void main() {
  // Where an edit's magnet places the point the case's `cursor` holds over
  // its `segments`, read through the identity. The fixture's
  // `snapThresholdPx` is held to the rule's, exactly.
  conformance('map.edit.snap', (c) {
    holdConstants(c, {'snapThresholdPx': snapThresholdPx});
    final input = c.inputMap;
    final segments = [
      for (final line in input['segments'] as List<Object?>)
        [for (final position in line as List<Object?>) _position(position)],
    ];
    final snap = snapToActiveSegments(
      _position(input['cursor']),
      segments,
      _identity,
    );
    expectAgrees({
      'lngLat': snap.position,
      'snapped': snap.isSnapped,
    }, c.expect);
  });
}

List<double> _position(Object? json) {
  if (json is! List<Object?>) fail('a position is not a list');
  return [
    for (final item in json)
      if (item is num) item.toDouble() else fail('a position holds no number'),
  ];
}
