/// The degrees of one turn.
const double _degreesPerTurn = 360;

/// The compass bearing [degrees], an angle from north within [-180, 180] as
/// `atan2` answers one, written within [0, 360).
///
/// One under zero is brought into the turn, a negative zero reads as zero,
/// and one so close under zero that a turn added to it rounds to a whole turn
/// is north. `NaN` stays `NaN`.
double compassBearing(double degrees) {
  final bearing = degrees < 0 ? degrees + _degreesPerTurn : degrees + 0.0;
  return bearing >= _degreesPerTurn ? 0 : bearing;
}
