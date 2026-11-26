import 'package:mountaya_elements_flutter/src/map/rules/describe_marker_pin.dart';
import 'package:mountaya_tool/conformance.dart';

import 'rule_fixtures.dart';

void main() {
  // The pin a marker given no view of its own is drawn as, through the
  // internal rule the renderer draws, over a glyph set holding the fixture's
  // `heldGlyphs` and no other. The pin's sizes and colours are held to the
  // rule's own; the held glyphs are the input every case reads.
  conformance('map.marker.pin', (c) {
    holdConstants(
      c,
      {
        'diameter': markerPinDiameter,
        'dotSize': markerPinDotSize,
        'glyphSize': markerPinGlyphSize,
        'markColor': markerPinMarkColor,
        'ringWidth': markerPinRingWidth,
      },
      inputs: const {'heldGlyphs'},
    );
    final constants = c.fixture.constants ?? const {};
    final set = heldSet(texts(constants['heldGlyphs'], '`heldGlyphs`'));
    final input = c.inputMap;
    final pin = describeMarkerPin(
      color: input['color'] as String?,
      glyph: input['glyph'] as String?,
      set: set,
    );
    expectAgrees({
      'centre': switch (pin.glyph) {
        final String glyph => {
          'color': pin.centreColor,
          'glyph': glyph,
          'size': pin.centreSize,
        },
        null => {'color': pin.centreColor, 'dot': pin.centreSize},
      },
      'diameter': pin.diameter,
      'fill': pin.fill,
      'ring': {'color': pin.ringColor, 'width': pin.ringWidth},
    }, c.expect);
  });
}
