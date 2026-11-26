import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// An equipped waypoint whose author wrote [description].
rest_schema.ItineraryWaypoint _waypoint(String description) =>
    rest_schema.ItineraryWaypoint.fromJson({
      'amenities': ['water'],
      'created_at': '1970-01-01T00:00:00Z',
      'created_by': {'id': 'user'},
      'description': description,
      'id': 'waypoint',
      'itinerary_id': 'itinerary',
      'mode': 'point',
      'position': 0,
      'revision': 1,
    });

const _units = UnitPreferences(language: 'en');

final _words = WaypointSummaryWords(
  amenities: 'Services',
  openingHours: (hours) => 'open $hours',
  cutoffAt: (moment) => 'cut-off $moment',
  stop: (stop) => 'stop $stop',
);

String? _headline(String description) =>
    waypointHeadline(_waypoint(description), _words, _units);

/// `geo.profile.waypoint-summary` describes places in words in every case; `CONTRACT-GAPS.md`
/// answers a description of white space alone, read past the set ECMAScript's trim removes.
void main() {
  test('a description of white space alone falls to the summary', () {
    for (final description in [
      '',
      ' ',
      '\t\n\r',
      '\u{3000}\u{a0}\u{feff}',
      '\u{2028}',
    ]) {
      expect(_headline(description), 'Services', reason: description);
    }
  });

  test('a description is read past the white space at its ends', () {
    expect(
      _headline(' \u{2003}Refuge du Goûter\u{202f}\n'),
      'Refuge du Goûter',
    );
  });

  test('a character no ECMAScript trim removes is part of the description', () {
    expect(_headline('\u0085'), '\u0085');
    expect(_headline('\u{200b}'), '\u{200b}');
  });
}
