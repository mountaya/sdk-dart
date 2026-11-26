import 'package:mountaya_elements_flutter/src/map/contracts/analysis_kind.dart';
import 'package:mountaya_elements_flutter/src/map/rules/analysis_layers.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'rule_fixtures.dart';

void main() {
  // The layers a Data API result of the case's kind draws through, from the
  // source `sourceId`, at its kind's rank, through the internal rule the
  // engine applies, the map's paint the shipped one with the case's patch
  // folded on as a consumer restyles a copy. The palette, the properties a
  // feature is stamped with and each kind's rank are held to the rule's own.
  conformance('map.analysis.layers', (c) {
    holdConstants(c, {
      'palette': {
        'directionsLine': directionsLineColor,
        'isochroneFillOpacity': isochroneFillOpacity,
        'isochroneOutline': {
          'color': isochroneOutlineColor,
          'width': isochroneOutlineWidth,
        },
        'matrixLine': {'color': matrixLineColor, 'opacity': matrixLineOpacity},
        'resultPoint': {
          'radius': resultPointRadius,
          'strokeColor': resultPointStrokeColor,
          'strokeWidth': resultPointStrokeWidth,
        },
      },
      'properties': {
        'color': featureColorProperty,
        'kind': featureKindProperty,
        'width': featureWidthProperty,
      },
      'ranks': {
        for (final kind in AnalysisKind.values)
          kind.id:
              analysisLayers(kind, 's', MapPaint.standard).firstOrNull?.rank ??
              -1,
      },
    });
    final input = c.inputMap;
    final named = input['kind'];
    final kind = AnalysisKind.values
        .where((kind) => kind.id == named)
        .firstOrNull;
    if (kind == null) throw StateError('no kind is called `$named`');
    final layers = analysisLayers(
      kind,
      input['sourceId'] as String,
      patchedPaint(input['paint']),
    );
    final ranks = {for (final layer in layers) layer.rank};
    if (ranks.length != 1) {
      throw StateError('the kind\'s layers draw at more than one rank');
    }
    expectAgrees({
      'layers': [for (final layer in layers) layer.toStyleJson()],
      'rank': ranks.single,
    }, c.expect);
  });
}
