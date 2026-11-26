import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'readout_stat.dart';

/// One figure a cursor readout states (`geo.profile.cursor-readout`): which
/// it is, and its value in meters.
///
/// Two are equal where they state one figure of the same number, as every Geo
/// value compares.
@immutable
final class ReadoutCell {
  /// The figure [stat] of [value] meters.
  const ReadoutCell({required this.stat, required this.value});

  /// The figure the cell states.
  final ReadoutStat stat;

  /// Its value, in meters.
  final double value;

  @override
  bool operator ==(Object other) =>
      other is ReadoutCell &&
      other.stat == stat &&
      geoEquals(other.value, value);

  @override
  int get hashCode => Object.hash(stat, geoHash(value));

  @override
  String toString() => 'ReadoutCell(${stat.id}, $value)';
}
