import '../../geodesy/rules/geo_equals.dart';
import 'itinerary_stroke_kind.dart';

/// One of the three strokes an itinerary drawn from data is drawn with, as its
/// tiles are (`geo.style.itinerary-stroke`): the solid line, the provisional
/// dashed line, and the casing beneath either.
///
/// A line's colour is a literal MapLibre parses, `#2b8a3e`, or an expression it
/// reads from each feature, `['get', 'mtyaColor']`, so one layer draws a source
/// holding several itineraries. The casing is drawn in the paint's own colour
/// and takes none of its caller's. Two are equal where they are the same stroke
/// in the same colour, a JSON value compared member by member.
final class ItineraryStroke {
  /// The solid stroke, in [color], a literal or an expression.
  const ItineraryStroke.line(Object this.color)
    : kind = ItineraryStrokeKind.line;

  /// The provisional stroke, in [color], a literal or an expression.
  const ItineraryStroke.dashed(Object this.color)
    : kind = ItineraryStrokeKind.dashed;

  /// The casing beneath a stroke, in the paint's own colour.
  const ItineraryStroke.casing()
    : kind = ItineraryStrokeKind.casing,
      color = null;

  /// Which stroke this is.
  final ItineraryStrokeKind kind;

  /// The stroke's colour, a literal or an expression, or `null` for the
  /// casing, which takes the paint's.
  final Object? color;

  @override
  bool operator ==(Object other) =>
      other is ItineraryStroke &&
      other.kind == kind &&
      geoEquals(other.color, color);

  @override
  int get hashCode => Object.hash(kind, geoHash(color));

  @override
  String toString() => 'ItineraryStroke.${kind.name}($color)';
}
