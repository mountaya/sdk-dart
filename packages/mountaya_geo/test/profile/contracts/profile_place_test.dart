import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('an itinerary place is marked where it stands, with what it says', () {
    final cutoff = DateTime.utc(2026, 8, 29, 10, 30);
    final details = WaypointDetails(
      amenities: const [rest_schema.WaypointAmenity.water],
      timing: WaypointDetailsTiming(cutoffAt: cutoff, stopDuration: 900),
    );
    final place = ProfilePlace.of(
      ItineraryPlace(
        id: 'hut',
        lngLat: const [6.86, 45.83],
        name: 'Refuge',
        color: '#e03131',
        glyph: const rest_schema.WaypointIcon('hut'),
        details: details,
      ),
    );

    expect(
      place.placement,
      const ProfileWaypointAtPosition(id: 'hut', position: [6.86, 45.83]),
    );
    expect(place.name, 'Refuge');
    expect(place.color, '#e03131');
    expect(place.glyph, 'hut');
    expect(place.details, details);
    expect(place.cutoffAt, cutoff);
    expect(place.dividesRoute, isTrue);
  });

  test('a place that states no timing publishes no cut-off', () {
    const place = ProfilePlace(
      placement: ProfileWaypointAtDistance(id: 'gate', distance: 250),
    );

    expect(place.cutoffAt, isNull);
    expect(
      place.dividesRoute,
      isFalse,
      reason: 'a bare marker divides nothing',
    );
  });
}
