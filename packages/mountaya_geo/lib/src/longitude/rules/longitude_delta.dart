import 'wrap_longitude_past_range.dart';

/// The signed short way from the longitude [from] to the longitude [to], in
/// degrees, positive eastward (`geo.longitude.wrap`).
///
/// It is the plain difference where it is at most half a turn, half a turn
/// included either way, and the difference wrapped by whole turns otherwise:
/// from 179.9 to -179.9 is 0.2, and from 0 to 180 is 180. A longitude that is
/// not finite answers `NaN`.
double longitudeDelta(double from, double to) =>
    wrapLongitudePastRange(to - from);
