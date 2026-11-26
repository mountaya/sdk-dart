import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'profile_span.dart';

/// A stretch of an itinerary's distance axis, its two ends in meters from the
/// itinerary's start: the window a profile is drawn over, and the stretch a
/// reader points at.
///
/// Its ends may be given in either order, and every rule that reads one reads
/// it in order. Two are equal where they hold the same numbers, as every Geo
/// value compares.
@immutable
final class ProfileRange implements ProfileSpan<ProfileRange> {
  /// The stretch from [from] to [to].
  const ProfileRange({required this.from, required this.to});

  /// Where the stretch starts, in meters from the start of the itinerary.
  @override
  final double from;

  /// Where the stretch ends, in meters from the start of the itinerary.
  @override
  final double to;

  @override
  ProfileRange spanning(double from, double to) =>
      ProfileRange(from: from, to: to);

  @override
  bool operator ==(Object other) =>
      other is ProfileRange &&
      geoEquals(other.from, from) &&
      geoEquals(other.to, to);

  @override
  int get hashCode => Object.hash(geoHash(from), geoHash(to));

  @override
  String toString() => 'ProfileRange($from, $to)';
}
