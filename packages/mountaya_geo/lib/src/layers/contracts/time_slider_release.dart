import 'package:meta/meta.dart';

/// What a time slider commits as a reader lets its thumb go
/// (`geo.layers.time-slider`): the instant to pin, or none, which follows the
/// clock again.
///
/// Two are equal where they pin one moment, or both none.
@immutable
final class TimeSliderRelease {
  /// A release pinning [pin], or none where it is `null`.
  const TimeSliderRelease({required this.pin});

  /// The instant the release pins, in UTC, or `null` where it pins none,
  /// which a layers selection's `setInstant` takes as it is.
  final DateTime? pin;

  @override
  bool operator ==(Object other) =>
      other is TimeSliderRelease &&
      switch ((other.pin, pin)) {
        (null, null) => true,
        (final DateTime a?, final DateTime b?) => a.isAtSameMomentAs(b),
        _ => false,
      };

  @override
  int get hashCode => pin?.microsecondsSinceEpoch.hashCode ?? 0;

  @override
  String toString() => 'TimeSliderRelease(pin: ${pin?.toUtc()})';
}
