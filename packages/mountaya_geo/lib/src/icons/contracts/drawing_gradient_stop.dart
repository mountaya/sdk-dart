import '../../geodesy/rules/geo_equals.dart';
import '../../style/contracts/hex_color.dart';

/// One stop of a drawing's gradient: the [color] it reaches at [offset], from
/// 0 at the gradient's start to 1 at its end.
///
/// Two are equal where both members are.
final class DrawingGradientStop {
  /// The stop of [color] at [offset].
  const DrawingGradientStop({required this.offset, required this.color});

  /// Where the stop stands along the gradient, from 0 to 1.
  final double offset;

  /// The colour the gradient reaches at the stop, its opacity among it.
  final HexColor color;

  @override
  bool operator ==(Object other) =>
      other is DrawingGradientStop &&
      geoEquals(other.offset, offset) &&
      other.color == color;

  @override
  int get hashCode => Object.hash(geoHash(offset), color);

  @override
  String toString() => 'DrawingGradientStop(offset: $offset, color: $color)';
}
