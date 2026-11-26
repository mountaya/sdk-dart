import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'section_chip_stat.dart';

/// One figure a section chip states about its leg
/// (`geo.profile.section-chips`): which it is, and its value in meters or
/// degrees.
///
/// Two are equal where they state one figure of the same number, as every Geo
/// value compares.
@immutable
final class SectionChipCell {
  /// The figure [stat] of [value].
  const SectionChipCell({required this.stat, required this.value});

  /// The figure the cell states.
  final SectionChipStat stat;

  /// Its value, in meters or, for the grade, degrees.
  final double value;

  @override
  bool operator ==(Object other) =>
      other is SectionChipCell &&
      other.stat == stat &&
      geoEquals(other.value, value);

  @override
  int get hashCode => Object.hash(stat, geoHash(value));

  @override
  String toString() => 'SectionChipCell(${stat.id}, $value)';
}
