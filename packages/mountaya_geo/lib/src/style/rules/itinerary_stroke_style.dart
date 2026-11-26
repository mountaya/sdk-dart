import '../contracts/itinerary_stroke.dart';
import '../contracts/itinerary_stroke_kind.dart';
import '../contracts/line_layer_style.dart';
import '../contracts/map_paint.dart';

/// How [stroke] draws under [paint], [MapPaint.standard] unless the caller
/// hands its own (`geo.style.itinerary-stroke`), so an itinerary drawn from
/// data, a directions answer or a draft looks as the itineraries the tiles
/// draw.
///
/// Every stroke draws round, `line-cap` and `line-join` `round`, at a
/// `line-width` interpolated linearly on zoom over a flat table of zoom and
/// width pairs, `['interpolate', ['linear'], ['zoom'], 7, 2, 10, 2, 13, 3, 16,
/// 5]`. The line paints in its colour over the paint's `lineWidthStops`; the
/// dashed stroke paints in its colour over the same table, in the paint's
/// `dashArray` at its `dashedOpacity`; and the casing paints in the paint's
/// `casingColor` at its `casingOpacity` over its `casingWidthStops`. Each table
/// and dash is written as the paint holds it.
///
/// The answer is the style of a layer of type `line`; the layer's id, source,
/// source layer and filter are the caller's, and a casing is added before the
/// line it lies beneath, since two layers of one rank draw in the order they
/// are added.
LineLayerStyle itineraryStrokeStyle(ItineraryStroke stroke, {MapPaint? paint}) {
  final itinerary = (paint ?? MapPaint.standard).itinerary;
  return switch (stroke.kind) {
    ItineraryStrokeKind.line => LineLayerStyle(
      layout: _roundLineLayout,
      paint: {
        'line-color': stroke.color,
        'line-width': _zoomInterpolatedWidth(itinerary.lineWidthStops),
      },
    ),
    ItineraryStrokeKind.dashed => LineLayerStyle(
      layout: _roundLineLayout,
      paint: {
        'line-color': stroke.color,
        'line-dasharray': List<Object?>.unmodifiable(itinerary.dashArray),
        'line-opacity': itinerary.dashedOpacity,
        'line-width': _zoomInterpolatedWidth(itinerary.lineWidthStops),
      },
    ),
    ItineraryStrokeKind.casing => LineLayerStyle(
      layout: _roundLineLayout,
      paint: {
        'line-color': itinerary.casingColor,
        'line-opacity': itinerary.casingOpacity,
        'line-width': _zoomInterpolatedWidth(itinerary.casingWidthStops),
      },
    ),
  };
}

/// The layout every stroke of an itinerary shares: round caps and joins, which
/// make a routed line read as one drawn line, where a butt cap notches every
/// vertex and a mitre join throws a spike off every switchback.
const Map<String, Object?> _roundLineLayout = {
  'line-cap': 'round',
  'line-join': 'round',
};

/// The `line-width` expression a flat table of zoom and width pairs reads as:
/// each width at its zoom, interpolated linearly between them.
List<Object?> _zoomInterpolatedWidth(List<double> stops) => List.unmodifiable([
  'interpolate',
  ['linear'],
  ['zoom'],
  ...stops,
]);
