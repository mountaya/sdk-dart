import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'profile_class.dart';
import 'readout_cell.dart';

/// What a profile states about the sample its cursor stands on: the hover
/// card, and the readout a screen reader hears (`geo.profile.cursor-readout`),
/// one reading so the two never say different figures.
///
/// Two are equal where they state the same cells, the same grade and the same
/// stretch, as every Geo value compares.
@immutable
final class ProfileReadout {
  /// The readout stating [cells], [grade] and [stretch].
  const ProfileReadout({
    required this.cells,
    required this.grade,
    required this.stretch,
  });

  /// The figures asked for, in the order asked, each with a value.
  final List<ReadoutCell> cells;

  /// The grade at the sample, in degrees, negative for a descent, `null`
  /// where none reads.
  final double? grade;

  /// The classified stretch the sample stands in, which names it and colours
  /// it, `null` in none.
  final ProfileClass? stretch;

  @override
  bool operator ==(Object other) =>
      other is ProfileReadout &&
      geoEquals(other.cells, cells) &&
      geoEquals(other.grade, grade) &&
      other.stretch == stretch;

  @override
  int get hashCode => Object.hash(geoHash(cells), geoHash(grade), stretch);

  @override
  String toString() =>
      'ProfileReadout($cells, grade: $grade, '
      'stretch: $stretch)';
}
