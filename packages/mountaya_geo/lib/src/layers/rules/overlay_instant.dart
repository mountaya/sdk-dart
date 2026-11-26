/// The moment a map's time-aware surfaces show (`geo.layers.overlay-instant`):
/// the instant [pinned], as it is, to the millisecond, whatever the clock
/// reads, or, with none pinned, the start of the minute the clock's reading
/// [now] falls in, in UTC.
///
/// The reading is floored to a whole minute from the epoch, so every surface
/// that reads it shows one moment, the moment moves when the minute does, and
/// a reading before the epoch falls in the minute before it. A pin that names
/// no instant is none pinned: a `DateTime` always names one, so a caller
/// holding a pin as text hands `null` where it names none (`parseTimestamp`).
/// No Dart clock reads no instant, so there is always a moment to show.
///
/// It reads no clock: [now] is the caller's, the clock seam's reading in the
/// elements (`package:clock`), so a host that pins or replays time moves the
/// moment with it.
DateTime overlayInstant(DateTime? pinned, DateTime now) {
  if (pinned != null) return pinned;
  final reading = now.microsecondsSinceEpoch;
  // Dart's `%` on integers is never negative, so this floors where `~/`
  // would truncate a reading before the epoch toward it.
  return DateTime.fromMicrosecondsSinceEpoch(
    reading - reading % Duration.microsecondsPerMinute,
    isUtc: true,
  );
}
