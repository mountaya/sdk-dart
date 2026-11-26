/// What Trail writes of a navigation as it runs, and of a place's cut-off: each a function of what
/// it is handed, the moment it is read at among it, so the screen only calls them.
library;

import 'package:mountaya_geo/mountaya_geo.dart';

import 'words.dart';

// trail: trail.progress
/// The sentence of the maneuver ahead in [state], the departure's before the first position is
/// read, in the words the voice says it with, or `null` before a route lands.
String? instructionOf(NavigationState state) {
  final steps = state.route?.steps ?? const [];
  if (steps.isEmpty) return null;
  final progress = state.progress;
  final ahead = progress == null ? 0 : progress.next ?? progress.step;
  return sentence(stepInstruction(steps[ahead.clamp(0, steps.length - 1)]));
}

/// The distance and the time left of [state]'s route in [units], and the arrival, [now] plus the
/// time left, as its time of day alone, short, in [language] and [timeZone], left out while
/// [timeZone] is `null`, before the device's zone is read and where the device names none, and
/// where the tz database holds no zone of that name; `null` before a position is read.
String? progressOf(
  NavigationState state, {
  required UnitPreferences units,
  required String language,
  required String? timeZone,
  required DateTime now,
}) {
  final left = state.progress?.toArrival;
  if (left == null) return null;
  final seconds = left.duration;
  return Words.progress(
    distance: formatDistance(left.distance, units),
    duration: formatDuration(left.duration, units),
    arrival: timeZone != null && seconds != null && seconds.isFinite
        ? formatDateTime(
            now.add(Duration(milliseconds: (seconds * 1000).round())),
            language,
            timeZone,
            timeLength: TimeLength.short,
          )
        : null,
  );
}

// trail: trail.profile
/// The writer of each cut-off's words, its date medium and its time of day short, in [language]
/// and [timeZone], or `null` where no cut-off can be written: while [timeZone] is `null`, before
/// the device's zone is read and where the device names none, and where the tz database holds no
/// zone of that name. The elements write no cut-off without a writer, so Trail leaves each one out
/// rather than write it in another zone, as ISO 8601 writes it, or as an empty word.
String Function(DateTime cutoff)? cutoffWriterOf({
  required String language,
  required String? timeZone,
}) {
  if (timeZone == null) return null;
  String? written(DateTime cutoff) => formatDateTime(
    cutoff,
    language,
    timeZone,
    dateLength: DateLength.medium,
    timeLength: TimeLength.short,
  );
  // `formatDateTime` answers `null` for the zone's name alone, whatever the moment, so a zone it
  // writes one moment in, it writes every moment in.
  if (written(DateTime.utc(1970)) == null) return null;
  return (cutoff) =>
      written(cutoff) ??
      (throw StateError('formatDateTime no longer writes in $timeZone.'));
}
