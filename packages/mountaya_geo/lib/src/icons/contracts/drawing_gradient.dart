import '../../geodesy/rules/geo_equals.dart';
import 'drawing_gradient_stop.dart';

/// A linear gradient a drawing's shape is filled with: from its start [from]
/// to its end [to], each `[x, y]` in the drawing's units, through its [stops]
/// in order.
///
/// Before its start the gradient is its first stop's colour, and past its end
/// its last stop's, as SVG pads a gradient. Two are equal where every member
/// is.
final class DrawingGradient {
  /// The gradient from [from] to [to] through [stops].
  const DrawingGradient({
    required this.from,
    required this.to,
    required this.stops,
  });

  /// Where the gradient starts, `[x, y]` in the drawing's units.
  final List<double> from;

  /// Where the gradient ends, `[x, y]` in the drawing's units.
  final List<double> to;

  /// The gradient's stops, by their offset, two or more.
  final List<DrawingGradientStop> stops;

  @override
  bool operator ==(Object other) =>
      other is DrawingGradient &&
      geoEquals(other.from, from) &&
      geoEquals(other.to, to) &&
      geoEquals(other.stops, stops);

  @override
  int get hashCode => Object.hash(geoHash(from), geoHash(to), geoHash(stops));

  @override
  String toString() => 'DrawingGradient(from: $from, to: $to, stops: $stops)';
}
