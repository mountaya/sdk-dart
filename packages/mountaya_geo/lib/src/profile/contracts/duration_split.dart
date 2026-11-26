import 'package:meta/meta.dart';

/// A duration as a reader is shown it: whole hours, never carried into days,
/// and the minutes past them, from 0 to 59 (`geo.profile.split-duration`).
@immutable
final class DurationSplit {
  /// A duration of [hours] and [minutes].
  const DurationSplit({required this.hours, required this.minutes});

  /// The whole hours.
  final int hours;

  /// The minutes past [hours], from 0 to 59.
  final int minutes;

  @override
  bool operator ==(Object other) =>
      other is DurationSplit &&
      other.hours == hours &&
      other.minutes == minutes;

  @override
  int get hashCode => Object.hash(hours, minutes);

  @override
  String toString() => 'DurationSplit(hours: $hours, minutes: $minutes)';
}
