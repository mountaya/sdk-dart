import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../geodesy/rules/geo_equals.dart';
import 'stat_strip_stat.dart';

/// One figure the stat strip states (`geo.profile.stat-strip`): which it is,
/// and its value in meters, seconds or degrees, or the difficulty as the
/// itinerary writes it, before a formatter writes any of it for a reader.
///
/// A cell of every figure but the difficulty holds its [number]; the
/// difficulty's holds its [difficulty]. Two are equal where they are of one
/// figure and hold the same value, a number as the same number and a
/// difficulty as written.
@immutable
final class StatStripCell {
  /// The figure [stat] of [number], any figure but the difficulty.
  const StatStripCell.figure({required this.stat, required double this.number})
    : assert(stat != StatStripStat.difficulty, 'a difficulty is no number'),
      difficulty = null;

  /// The hardest [difficulty], as the itinerary writes it.
  const StatStripCell.difficulty(
    rest_schema.TrailDifficultyType this.difficulty,
  ) : stat = StatStripStat.difficulty,
      number = null;

  /// The figure the cell states.
  final StatStripStat stat;

  /// The cell's value where it is a number, `null` for the difficulty.
  final double? number;

  /// The difficulty, as the itinerary writes it, `null` for every other
  /// figure.
  final rest_schema.TrailDifficultyType? difficulty;

  @override
  bool operator ==(Object other) =>
      other is StatStripCell &&
      other.stat == stat &&
      geoEquals(other.number, number) &&
      other.difficulty == difficulty;

  @override
  int get hashCode => Object.hash(stat, geoHash(number), difficulty);

  @override
  String toString() => 'StatStripCell(${stat.id}, ${difficulty ?? number})';
}
