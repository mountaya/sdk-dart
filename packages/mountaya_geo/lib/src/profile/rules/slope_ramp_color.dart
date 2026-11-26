import '../contracts/slope_ramp_stop.dart';

/// The ramp an ascent paints from, in ascending degrees, the
/// `ascentRampStops` `geo/slope-ramp.json` declares: green to 2 degrees, then
/// yellow, orange, red and a deep red from 22 degrees.
const List<SlopeRampStop> ascentSlopeRamp = [
  SlopeRampStop(color: '#66BB6A', degrees: 0),
  SlopeRampStop(color: '#66BB6A', degrees: 2),
  SlopeRampStop(color: '#FFEB3B', degrees: 3),
  SlopeRampStop(color: '#FF9800', degrees: 6),
  SlopeRampStop(color: '#F44336', degrees: 11),
  SlopeRampStop(color: '#B71C1C', degrees: 22),
];

/// The ramp a descent paints from, by its magnitude, in ascending degrees, the
/// `descentRampStops` `geo/slope-ramp.json` declares: the green level ground
/// shares with an ascent, then blues that deepen to 22 degrees.
const List<SlopeRampStop> descentSlopeRamp = [
  SlopeRampStop(color: '#66BB6A', degrees: 0),
  SlopeRampStop(color: '#64B5F6', degrees: 2),
  SlopeRampStop(color: '#29B6F6', degrees: 3),
  SlopeRampStop(color: '#1E88E5', degrees: 6),
  SlopeRampStop(color: '#1565C0', degrees: 11),
  SlopeRampStop(color: '#0D47A1', degrees: 22),
];

/// The colour a slope that is no number paints: a neutral grey, on no ramp.
const String _noSlopeColor = '#94a3b8';

/// The colour a slope of [degrees] paints on a curve, `#rrggbb` in lower case
/// (`geo.profile.slope-ramp`).
///
/// An ascent reads [ascentSlopeRamp] and a descent [descentSlopeRamp] by its
/// magnitude, and level ground the first ascent stop. Between two stops each
/// channel is the straight mix of theirs, rounded to the nearest whole number,
/// a half up; at or past the last stop it is the last colour. A slope that is
/// not a number paints a neutral grey, `#94a3b8`.
String slopeRampColor(double degrees) {
  if (degrees.isNaN) return _noSlopeColor;
  if (degrees > 0) return _rampColor(ascentSlopeRamp, degrees).toLowerCase();
  if (degrees < 0) return _rampColor(descentSlopeRamp, -degrees).toLowerCase();
  return ascentSlopeRamp.first.color.toLowerCase();
}

/// The colour [stops] paint at [magnitude].
String _rampColor(List<SlopeRampStop> stops, double magnitude) {
  if (magnitude <= stops.first.degrees) return stops.first.color;
  if (magnitude >= stops.last.degrees) return stops.last.color;
  for (var index = 1; index < stops.length; index++) {
    final lower = stops[index - 1];
    final upper = stops[index];
    if (magnitude <= upper.degrees) {
      final span = upper.degrees - lower.degrees;
      final ratio = span == 0 ? 0.0 : (magnitude - lower.degrees) / span;
      return _mixed(lower.color, upper.color, ratio);
    }
  }
  return stops.last.color;
}

/// The colour [ratio] of the way from [from] to [to], channel by channel.
String _mixed(String from, String to, double ratio) {
  final channels = StringBuffer('#');
  for (var channel = 0; channel < 3; channel++) {
    final start = int.parse(
      from.substring(1 + 2 * channel, 3 + 2 * channel),
      radix: 16,
    );
    final end = int.parse(
      to.substring(1 + 2 * channel, 3 + 2 * channel),
      radix: 16,
    );
    final value = start + (end - start) * ratio;
    final whole = value.floorToDouble();
    final rounded = value - whole >= 0.5 ? whole + 1 : whole;
    channels.write(rounded.toInt().toRadixString(16).padLeft(2, '0'));
  }
  return channels.toString();
}
