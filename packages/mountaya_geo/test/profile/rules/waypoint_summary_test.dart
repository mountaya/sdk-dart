import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A waypoint whose contact states [openingHours] and whose timing states a cut-off and a stop.
rest_schema.ItineraryWaypoint _waypoint(String openingHours) =>
    rest_schema.ItineraryWaypoint.fromJson({
      'amenities': const <Object?>[],
      'created_at': '1970-01-01T00:00:00Z',
      'created_by': {'id': 'user'},
      'id': 'waypoint',
      'itinerary_id': 'itinerary',
      'mode': 'point',
      'position': 0,
      'revision': 1,
      'timing': {'cutoff_at': '2026-07-14T09:00:00Z', 'stop_duration': 900},
      'contact': {'opening_hours': openingHours},
    });

const _units = UnitPreferences(language: 'en');

final _words = WaypointSummaryWords(
  amenities: 'Services',
  openingHours: (hours) => 'open $hours',
  cutoffAt: (moment) => 'cut-off $moment',
  stop: (stop) => 'stop $stop',
);

/// `geo.profile.waypoint-summary` states opening hours that hold text in every case;
/// `CONTRACT-GAPS.md` answers the empty ones.
void main() {
  test('empty opening hours fall through to the cut-off', () {
    expect(
      waypointSummary(
        _waypoint(''),
        _words,
        _units,
        formatCutoffAt: (_) => '09:00',
      ),
      'cut-off 09:00',
    );
  });

  test(
    'empty opening hours fall through to the stop where no cut-off is spelled',
    () {
      expect(waypointSummary(_waypoint(''), _words, _units), 'stop 15m');
    },
  );

  test('opening hours that hold text win', () {
    expect(
      waypointSummary(_waypoint('8:00 to 18:00'), _words, _units),
      'open 8:00 to 18:00',
    );
  });
}
