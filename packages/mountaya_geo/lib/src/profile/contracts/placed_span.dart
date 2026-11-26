import 'package:meta/meta.dart';

import '../../geodesy/rules/geo_equals.dart';
import 'profile_span.dart';

/// A stretch placed under a profile's chart, its band strip or its section
/// chips (`geo.profile.window-spans`): the stretch as given, its place in the
/// list given, its two ends in order, and where its start and its end are
/// drawn across the plot, held to the frame, the end always past the start.
///
/// Two are equal where the stretches are, at one place in the list, with the
/// same numbers.
@immutable
final class PlacedSpan<S extends ProfileSpan<S>> {
  /// The stretch [span], the [index]th given, drawn from [start] to [end].
  const PlacedSpan({
    required this.span,
    required this.index,
    required this.from,
    required this.to,
    required this.start,
    required this.end,
  });

  /// The stretch as the caller gave it.
  final S span;

  /// The stretch's place in the list the caller gave, from zero.
  final int index;

  /// Where the stretch starts, in meters from the start of the itinerary: the
  /// lower of its ends.
  final double from;

  /// Where the stretch ends: the higher of its ends.
  final double to;

  /// How far across the plot the stretch's start is drawn.
  final double start;

  /// How far across the plot the stretch's end is drawn.
  final double end;

  @override
  bool operator ==(Object other) =>
      other is PlacedSpan<S> &&
      other.span == span &&
      other.index == index &&
      geoEquals(
        [other.from, other.to, other.start, other.end],
        [from, to, start, end],
      );

  @override
  int get hashCode => Object.hash(span, index, geoHash([from, to, start, end]));

  @override
  String toString() =>
      'PlacedSpan($span, index: $index, from: $from, to: $to, '
      'start: $start, end: $end)';
}
