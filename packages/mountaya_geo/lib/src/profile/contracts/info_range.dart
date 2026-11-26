import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';

/// One entry of a segment's analysis, as the wire's `slope_info`,
/// `surface_info` and the rest carry it: an inclusive range of vertex indexes
/// and the value that holds over it (`geo.profile.info-bands`).
///
/// The indexes count the vertices of every line the segment holds, laid end to
/// end. Two are equal where they hold the same indexes and equal values, as
/// every Geo value compares: a value that is no number equals another that is
/// none, and 0 is another value than -0.
@immutable
final class InfoRange<T> {
  /// An entry holding [value] from vertex [fromIndex] to vertex [toIndex].
  const InfoRange({
    required this.fromIndex,
    required this.toIndex,
    required this.value,
  });

  /// The index of the range's first vertex.
  final int fromIndex;

  /// The index of its last vertex.
  final int toIndex;

  /// The value over the range.
  final T value;

  @override
  bool operator ==(Object other) =>
      other is InfoRange<T> &&
      other.fromIndex == fromIndex &&
      other.toIndex == toIndex &&
      geoEquals(other.value, value);

  @override
  int get hashCode => Object.hash(fromIndex, toIndex, geoHash(value));

  @override
  String toString() => 'InfoRange($fromIndex, $toIndex, $value)';
}
