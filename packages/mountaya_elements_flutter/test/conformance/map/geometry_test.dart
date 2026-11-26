/// What a map's preview, highlight and emphasis hold, run through the
/// published libraries alone.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.geometry.slots', (c) {
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final slots = [...GeometrySlot.values]
      ..sort((a, b) => a.id.compareTo(b.id));
    final answers = <Object?>[];
    for (final written in listOf(c.inputMap['steps'])) {
      final step = objectOf(written);
      final named = textOf(step['slot']);
      final slot = GeometrySlot.values.firstWhere(
        (each) => each.id == named,
        orElse: () => fail('no slot is called `$named`'),
      );
      final geometry = step['geometry'] == null
          ? null
          : GeoJsonGeometry.fromJson(step['geometry']);
      final color = step['color'] as String?;
      switch (textOf(step['step'])) {
        case 'set':
          map.setGeometry(geometry, slot, color: color);
        case 'edit':
          map.editGeometry(slot, geometry: geometry, color: color);
        case 'clear':
          map.clearGeometry(slot);
        case final other:
          fail('no step is called `$other`');
      }
      answers.add({
        for (final each in slots)
          each.id: () {
            final holds = map.geometry(each);
            _holdDrawn(holds, each, map);
            return {'color': holds.color, 'geometry': holds.geometry?.toJson()};
          }(),
      });
    }
    map.close();
    expectAgrees(answers, c.expect);
  });
}

/// Fails the case where what [slot] holds is not what [map] draws for it.
void _holdDrawn(SlotGeometry held, GeometrySlot slot, MapEngine map) {
  MapSource? source;
  for (final each in map.state.sources) {
    if (each.id == 'mountaya-${slot.id}') source = each;
  }
  MapLayer? line;
  for (final each in map.state.layers) {
    if (each.id == 'mountaya-${slot.id}-line') line = each;
  }
  final geometry = held.geometry;
  if (geometry == null) {
    if (source != null || line != null) {
      fail('the ${slot.id} holds no geometry and draws one');
    }
    return;
  }
  final drawn = source?.data?.features ?? const [];
  if (drawn.length != 1 ||
      drawn.first.geometry?.toJson().toString() !=
          geometry.toJson().toString() ||
      line?.paint['line-color'] != held.color) {
    fail('the ${slot.id} draws other than it holds');
  }
}
