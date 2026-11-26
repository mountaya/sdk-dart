import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'profile_span.dart';

/// A stretch of an itinerary classified into a colour and a word: what a
/// hover card names and colours where a cursor stands in it
/// (`geo.profile.stretch-at`), and what the curve is painted in.
///
/// A caller states its own taxonomy this way, a surface, a way type or a
/// sponsor's sectors, and `slopeStretches` computes the one a profile derives,
/// its steepness. Two are equal where they hold the same numbers and the same
/// texts, as every Geo value compares.
@immutable
final class ProfileClass implements ProfileSpan<ProfileClass> {
  /// The stretch from [from] to [to], painted in [color] and read as [label].
  const ProfileClass({
    required this.from,
    required this.to,
    required this.color,
    required this.label,
  });

  /// Where the stretch starts, in meters from the start of the itinerary.
  @override
  final double from;

  /// Where the stretch ends, in meters from the start of the itinerary.
  @override
  final double to;

  /// The colour the stretch is painted in, any CSS colour, painted as given.
  final String color;

  /// The word the stretch reads as: a caller's own word, or the key of a slope
  /// bucket.
  final String label;

  @override
  ProfileClass spanning(double from, double to) =>
      ProfileClass(from: from, to: to, color: color, label: label);

  @override
  bool operator ==(Object other) =>
      other is ProfileClass &&
      geoEquals(other.from, from) &&
      geoEquals(other.to, to) &&
      other.color == color &&
      other.label == label;

  @override
  int get hashCode => Object.hash(geoHash(from), geoHash(to), color, label);

  @override
  String toString() => 'ProfileClass($from, $to, $color, $label)';
}
