import 'package:mountaya_client/mountaya_client.dart' show parseTimestamp;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../data/contracts/waypoint_details_property.dart';
import '../../format/rules/format_number.dart';
import '../../units/contracts/unit_preferences.dart';
import 'format_distance.dart';
import 'format_duration.dart';
import 'read_number.dart';

/// The decimals a `number` field keeps at most, every locale's own for a
/// plain number.
const int _numberFieldFractionDigits = 3;

/// How a place's custom field, [property], reads, by the format its author
/// declared (`geo.profile.waypoint-property-value`), since `3600` is a
/// duration, a distance or a number by what its author meant and a renderer
/// guessing from the digits is right two times in three.
///
/// A `duration`, a `distance` and a `number` whose value reads as a finite
/// number (`readNumber`) are written by the formatters for [units]: the
/// duration from seconds (`formatDuration`), the distance from meters in the
/// reader's system (`formatDistance`), and the number grouped as the language
/// groups it, with at most three decimals (`formatNumber`). A `date` is an
/// instant, written only by [formatInstant], since only the caller holds the
/// time zone to write it in: its value is read by the client's own anchor,
/// `parseTimestamp`, and one that names no instant reads as written, a date
/// shaped as one whose month, day, hour, minute, second or offset no clock
/// holds included, never rolled over into another instant. Any other field, a `text` and a `url` among them,
/// and a value its format cannot read, reads as written.
String waypointPropertyValue(
  WaypointDetailsProperty property,
  UnitPreferences units, {
  String Function(DateTime instant)? formatInstant,
}) {
  final value = property.value;
  final format = property.format;
  if (format == null) return value;
  if (format == rest_schema.WaypointPropertyFormat.date) {
    if (formatInstant == null) return value;
    final instant = rfc3339Instant(value);
    return instant == null ? value : formatInstant(instant);
  }
  final number = readNumber(value);
  if (!number.isFinite) return value;
  return switch (format) {
    rest_schema.WaypointPropertyFormat.duration => formatDuration(
      number,
      units,
    ),
    rest_schema.WaypointPropertyFormat.distance => formatDistance(
      number,
      units,
    ),
    rest_schema.WaypointPropertyFormat.number => formatNumber(
      number,
      units.language,
      maximumFractionDigits: _numberFieldFractionDigits,
    ),
    _ => value,
  };
}

/// The instant an RFC 3339 [text] names, with or without fractional seconds,
/// in UTC, read by the client's anchor (`transport.dates.reviver`), which holds
/// every field to its range; `null` for any other text.
DateTime? rfc3339Instant(String text) => parseTimestamp(text);
