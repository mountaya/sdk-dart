import 'wrap_longitude.dart';

/// [longitude] kept as it is written where it already lies within
/// [-180, 180], 180 included, and wrapped as `wrapLongitude` wraps it
/// otherwise (`geo.longitude.wrap`).
///
/// A longitude a reader or the wire wrote keeps its digits; one a map counted
/// past the antimeridian is brought back by whole turns. A longitude that is
/// not finite wraps to `NaN`.
double wrapLongitudePastRange(double longitude) =>
    longitude.abs() <= 180 ? longitude : wrapLongitude(longitude);
