import 'package:mountaya_elements_flutter/src/map/contracts/geometry_slot.dart';
import 'package:mountaya_elements_flutter/src/map/rules/analysis_layers.dart';
import 'package:mountaya_elements_flutter/src/map/rules/geometry_slot_layers.dart';
import 'package:mountaya_tool/conformance.dart';

import 'rule_fixtures.dart';

void main() {
  // How a geometry slot draws, through the internal rule the engine applies,
  // in the case's colour or the slot's own, in the map's paint with the case's
  // patch folded on: its source, its band and its layers. Each slot's source,
  // band and own colour, and the circle a highlighted point is drawn as, are
  // held to the rule's own.
  conformance('map.geometry.layers', (c) {
    holdConstants(c, {
      'point': {
        'radius': resultPointRadius,
        'strokeWidth': resultPointStrokeWidth,
      },
      'slots': {
        for (final slot in GeometrySlot.values)
          slot.id: {
            'color': slot.color,
            'rank': slot.rank,
            'sourceId': slot.sourceId,
          },
      },
    });
    final input = c.inputMap;
    final named = input['slot'];
    final slot = GeometrySlot.values
        .where((slot) => slot.id == named)
        .firstOrNull;
    if (slot == null) throw StateError('no slot is called `$named`');
    final layers = geometrySlotLayers(
      slot,
      input['color'] as String? ?? slot.color,
      patchedPaint(input['paint']),
    );
    expectAgrees({
      'layers': [for (final layer in layers) layer.toStyleJson()],
      'rank': slot.rank,
      'sourceId': slot.sourceId,
    }, c.expect);
  });
}
