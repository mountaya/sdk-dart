/// `geo.layers.hovered-itinerary` is an `api: false` capability: the properties it reads,
/// `segmentIdProperty` and `waypointIdProperty`, are Geo's own, published by no library (SPEC.md
/// section 7), so its runner reads them from `lib/src/` in a file of its own, and every `api: true`
/// runner of the layers reads the public libraries alone.
library;

import 'package:mountaya_geo/src/layers/rules/hovered_itinerary.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

Map<String, Object?> _object(Object? json, String what) => switch (json) {
  final Map<String, Object?> map => map,
  _ => fail('`$what` is not an object'),
};

List<Object?> _list(Object? json, String what) => switch (json) {
  final List<Object?> list => list,
  _ => fail('`$what` is not a list'),
};

void main() {
  conformance('geo.layers.hovered-itinerary', (c) {
    expectAgrees({
      'segmentProperty': segmentIdProperty,
      'waypointProperty': waypointIdProperty,
    }, c.fixture.constants);
    // A feature is handed over as the properties it carries, none where it
    // carries none, and its own `id` is never handed over, since the rule
    // never reads one.
    final hovered = hoveredItinerary([
      for (final feature in _list(c.inputMap['features'], 'features'))
        switch (_object(feature, 'a feature')['properties']) {
          null => const <String, Object?>{},
          final Map<String, Object?> properties => properties,
          final other => fail("a feature's `properties` is $other"),
        },
    ]);
    expectAgrees({
      'segmentId': hovered.segmentId,
      'waypointId': hovered.waypointId,
    }, c.expect);
  });
}
