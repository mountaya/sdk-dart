import '../../longitude/rules/wrap_longitude_past_range.dart';
import 'four_decimal_places.dart';

/// [position], `[longitude, latitude]` as the wire orders it, written for a
/// reader (`geo.format.lnglat`): latitude first with its hemisphere, then
/// longitude with its own, each to four decimal places, `45.9237°N 6.8652°E`.
///
/// A longitude is read as an angle: one from -180 to 180 is printed as
/// written, and one a map counted past the antimeridian is stated as the
/// meridian it names, so 197.5 is `162.5000°W`. A hemisphere is chosen after
/// rounding, so a value that prints as zero takes the positive one. The digits
/// and the decimal point are the same in every language, the contract's one
/// exemption from the locale services, since a locale's decimal comma beside
/// the comma that parts two coordinates is ambiguous.
///
/// `null` for a position that names no place: short of a longitude or a
/// latitude, or with either not finite. A latitude is printed as written, past
/// a pole included.
String? formatLngLat(List<double> position) {
  if (position.length < 2) return null;
  final longitude = position[0];
  final latitude = position[1];
  if (!longitude.isFinite || !latitude.isFinite) return null;
  return '${_coordinate(latitude, 'N', 'S')} '
      '${_coordinate(wrapLongitudePastRange(longitude), 'E', 'W')}';
}

String _coordinate(double value, String positive, String negative) {
  final digits = fourDecimalPlaces(value.abs());
  final printsAsZero = digits.runes.every(
    (rune) => rune == 0x30 || rune == 0x2E,
  );
  final hemisphere = value < 0 && !printsAsZero ? negative : positive;
  return '$digits°$hemisphere';
}
