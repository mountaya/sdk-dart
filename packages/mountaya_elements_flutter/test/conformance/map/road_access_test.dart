import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/src/map/rules/read_road_access_stripe_image_id.dart';
import 'package:mountaya_elements_flutter/src/map/rules/road_access_layers_of.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'rule_fixtures.dart';

void main() {
  // The layers an itinerary source's restricted stretches are drawn on,
  // through the internal rule the engine applies, each with its rank and the
  // layer as MapLibre's style specification writes it. The constants are held
  // to the rule's own: the kinds most severe first, each kind's colour and
  // glyph, the stripe image's head, the stripes' opacity, the icons' size, the
  // width of a line stating none, the source layer and the two bands.
  conformance('map.road-access.layers', (c) {
    holdConstants(c, {
      'iconSize': roadAccessIconSize,
      'kindStyles': {
        for (final kind in RoadAccessKind.values)
          kind.id: {
            'color': roadAccessColor(kind).hex,
            'glyph': roadAccessGlyph(kind),
          },
      },
      'kinds': [for (final kind in RoadAccessKind.values) kind.id],
      'ranks': {
        'icons': LayerRank.itineraryPoint.rank,
        'stripes': LayerRank.itineraryRestriction.rank,
      },
      'sourceLayer': itineraryRestrictionSourceLayer,
      'stripeImagePrefix': roadAccessStripeImagePrefix,
      'stripeOpacity': roadAccessStripeOpacity,
      'unstatedLineWidth': unstatedLineWidth,
    });
    // Each kind's stripe image is the one the renderer reads back, and each
    // kind's warning names its glyph in its colour (`roadAccessIconImageId`).
    for (final kind in RoadAccessKind.values) {
      expectAgrees(
        readRoadAccessStripeImageId(roadAccessStripeImageId(kind))?.id,
        kind.id,
      );
    }
    final input = c.inputMap;
    final source = tile_schema.TileSource.fromJson(input['source']);
    final layers = roadAccessLayersOf(source, isShown: input['shown'] == true);
    expectAgrees([
      for (final layer in layers)
        {'layer': layer.toStyleJson(), 'rank': layer.rank},
    ], c.expect);
  });
}
