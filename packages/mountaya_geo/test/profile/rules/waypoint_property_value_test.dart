import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A `date` field valued [value].
WaypointDetailsProperty _date(String value) => WaypointDetailsProperty(
  key: 'when',
  label: 'When',
  value: value,
  format: rest_schema.WaypointPropertyFormat.date,
);

const UnitPreferences _units = UnitPreferences(language: 'en');

/// `geo.profile.waypoint-property-value` writes a `date` field through the
/// caller's formatter; these hold what that formatter is handed, which
/// `CONTRACT-GAPS.md` answers as the native SDKs do: the instant RFC 3339
/// reads, and a value that is no instant written as it stands.
void main() {
  test('a date field hands the formatter the instant its text names, in '
      'UTC', () {
    final handed = <DateTime>[];
    String formatter(DateTime instant) {
      handed.add(instant);
      return 'the moment';
    }

    expect(
      waypointPropertyValue(
        _date('2026-08-29T12:30:00+02:00'),
        _units,
        formatInstant: formatter,
      ),
      'the moment',
    );
    expect(
      waypointPropertyValue(
        _date('2026-08-29T10:30:00.25Z'),
        _units,
        formatInstant: formatter,
      ),
      'the moment',
    );
    expect(handed, [
      DateTime.utc(2026, 8, 29, 10, 30),
      DateTime.utc(2026, 8, 29, 10, 30, 0, 250),
    ]);
    expect(handed.map((instant) => instant.isUtc), everyElement(isTrue));
  });

  test('a date field whose text names no instant is written as it stands', () {
    final handed = <DateTime>[];
    for (final value in [
      '29 August',
      '2026-08-29',
      '2026-08-29T10:30Z',
      '2026-08-29T10:30:00',
      '',
    ]) {
      expect(
        waypointPropertyValue(
          _date(value),
          _units,
          formatInstant: (instant) {
            handed.add(instant);
            return 'the moment';
          },
        ),
        value,
        reason: value,
      );
    }
    expect(handed, isEmpty);
  });

  // `CONTRACT-GAPS.md`, `geo.profile.waypoint-card`: a field is read through the client's own
  // anchor, so a text shaped as RFC 3339 that names no real instant is written as it stands, as
  // `sdk-kotlin` writes it, and never rolled over into another instant.
  test('a date field shaped as an instant that names none is written as it '
      'stands', () {
    final handed = <DateTime>[];
    for (final value in [
      '2024-13-01T10:00:00Z',
      '2024-02-30T10:00:00Z',
      '2026-08-29T24:00:00Z',
      '2026-08-29T10:60:00Z',
      '2026-08-29T10:30:60Z',
      '2026-08-29T10:30:00+25:00',
      '2026-08-29t10:30:00z',
    ]) {
      expect(
        waypointPropertyValue(
          _date(value),
          _units,
          formatInstant: (instant) {
            handed.add(instant);
            return 'the moment';
          },
        ),
        value,
        reason: value,
      );
    }
    expect(handed, isEmpty);
  });
}
