/// Which markers a map pins, run through the published libraries alone.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.marker.lifecycle', (c) {
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final answers = <Object?>[];
    for (final written in listOf(c.inputMap['steps'])) {
      final step = objectOf(written);
      String? refused;
      try {
        switch (textOf(step['step'])) {
          case 'add':
            final marker = objectOf(step['marker']);
            map.addMarker(
              MapMarker(
                id: textOf(marker['id']),
                position: numbersOf(marker['lngLat']),
                color: marker['color'] as String?,
                glyph: marker['glyph'] as String?,
                label: marker['label'] as String?,
              ),
            );
          case 'edit':
            final patch = objectOf(step['patch'] ?? const <String, Object?>{});
            final unstated = textsOf(step['unstated'] ?? const <Object?>[]);
            String? stated(String member) =>
                unstated.contains(member) ? null : patch[member] as String?;
            final position = unstated.contains('lngLat')
                ? null
                : patch['lngLat'];
            map.editMarker(
              textOf(step['id']),
              position: position == null ? null : numbersOf(position),
              color: stated('color'),
              glyph: stated('glyph'),
              label: stated('label'),
            );
          case 'remove':
            map.removeMarker(textOf(step['id']));
          case final other:
            fail('no step is called `$other`');
        }
      } on MapException catch (error) {
        refused = error.kind.id;
      }
      answers.add({
        'markers': [
          for (final marker in map.state.markers)
            {
              'color': marker.color,
              'glyph': marker.glyph,
              'id': marker.id,
              'label': marker.label,
              'lngLat': marker.position,
            },
        ],
        'refused': refused,
      });
    }
    map.close();
    expectAgrees(answers, c.expect);
  });
}
