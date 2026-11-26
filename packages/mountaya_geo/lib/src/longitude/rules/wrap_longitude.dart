/// The longitude of the antimeridian, half a turn from the prime meridian.
const double _longitudeLimit = 180;

/// The degrees of one turn.
const double _degreesPerTurn = 360;

/// [longitude], in degrees, brought into [-180, 180) by whole turns, so the
/// antimeridian is written -180 and 190 is -170 (`geo.longitude.wrap`).
///
/// It is the remainder of the longitude past -180 by a turn, taken twice so a
/// negative one lands in the turn too, each a truncated remainder. The
/// arithmetic costs a longitude already in the range its last digits;
/// `wrapLongitudePastRange` keeps those. A longitude that is not finite names
/// no meridian and wraps to `NaN`.
double wrapLongitude(double longitude) =>
    ((longitude + _longitudeLimit).remainder(_degreesPerTurn) + _degreesPerTurn)
        .remainder(_degreesPerTurn) -
    _longitudeLimit;
