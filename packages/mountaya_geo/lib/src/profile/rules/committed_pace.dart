import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../units/contracts/speed_unit.dart';
import '../../units/rules/convert_speed.dart';

/// An itinerary's committed effective pace over its [segments], in km/h
/// (`geo.profile.committed-pace`): their total stored `distance`, in meters,
/// over their total stored `duration`, in seconds.
///
/// It is the pace that reproduces the duration the segments state, weighted
/// by duration, never the mean of each segment's own pace. A segment is left
/// out unless its distance is a finite number of zero or more and its duration
/// a finite number above zero: one with no timing is not counted as instant,
/// and a negative or non-finite figure never reaches the total. `null` where
/// no segment is left, none at all included.
double? committedPace(Iterable<rest_schema.ItinerarySegment> segments) {
  var meters = 0.0;
  var seconds = 0.0;
  for (final segment in segments) {
    final distance = segment.distance;
    final duration = segment.duration;
    if (distance == null || duration == null) continue;
    if (!(distance.isFinite &&
        distance >= 0 &&
        duration.isFinite &&
        duration > 0)) {
      continue;
    }
    meters += distance;
    seconds += duration;
  }
  if (seconds <= 0) return null;
  return convertSpeed(
    meters / seconds,
    SpeedUnit.meterPerSecond,
    SpeedUnit.kilometerPerHour,
  );
}
