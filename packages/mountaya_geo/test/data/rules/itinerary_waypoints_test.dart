import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// The wire's waypoint [id] at [geojson], every member no rule reads a
/// placeholder.
rest_schema.ItineraryWaypoint _waypoint(
  String id, {
  GeoJsonGeometry? geojson = const GeoJsonPoint([6.86, 45.83]),
  String? color,
  String? icon,
  String? name,
  String? description,
  rest_schema.WaypointTiming? timing,
  rest_schema.WaypointContact? contact,
  rest_schema.WaypointMedia? media,
}) => rest_schema.ItineraryWaypoint(
  amenities: const [],
  color: color,
  contact: contact,
  created_at: DateTime.utc(1970),
  created_by: const rest_schema.RelationToUser(id: 'user'),
  description: description,
  geojson: geojson,
  icon: icon == null ? null : rest_schema.WaypointIcon(icon),
  id: id,
  itinerary_id: 'itinerary',
  media: media,
  mode: rest_schema.WaypointMode.point,
  name: name,
  position: 0,
  properties: null,
  revision: 1,
  timing: timing,
);

/// `geo.data.itinerary-waypoints` places a waypoint at the first point its
/// geometry holds, in cases whose points all name places; these hold the edges
/// `CONTRACT-GAPS.md` answers, as the first SDK and both native SDKs do.
void main() {
  group('a place stands at the first point its geometry holds', () {
    test('at any depth of the collections it nests in', () {
      final places = itineraryWaypoints([
        _waypoint(
          'nested',
          geojson: const GeoJsonGeometryCollection([
            GeoJsonGeometryCollection([
              GeoJsonLineString([
                [6, 45],
                [6.1, 45],
              ]),
              GeoJsonGeometryCollection([
                GeoJsonPoint([6.1, 45.1, 1200]),
              ]),
            ]),
            GeoJsonPoint([7, 46]),
          ]),
        ),
      ]);
      expect(places.single.lngLat, [6.1, 45.1]);
    });

    test('a point that names no place is passed over for the next', () {
      final places = itineraryWaypoints([
        _waypoint(
          'past',
          geojson: const GeoJsonGeometryCollection([
            GeoJsonPoint([double.nan, 45]),
            GeoJsonPoint([6]),
            GeoJsonPoint([double.infinity, 45]),
            GeoJsonPoint([6.2, 45.2]),
          ]),
        ),
        _waypoint('nowhere', geojson: const GeoJsonPoint([6, double.nan])),
      ]);
      expect([for (final place in places) place.id], ['past']);
      expect(places.single.lngLat, [6.2, 45.2]);
    });

    test('a MultiPoint is no point', () {
      final places = itineraryWaypoints([
        _waypoint(
          'multi',
          geojson: const GeoJsonMultiPoint([
            [6, 45],
          ]),
        ),
        _waypoint(
          'after',
          geojson: const GeoJsonGeometryCollection([
            GeoJsonMultiPoint([
              [6, 45],
            ]),
            GeoJsonPoint([7, 46]),
          ]),
        ),
      ]);
      expect([for (final place in places) place.id], ['after']);
      expect(places.single.lngLat, [7, 46]);
    });
  });

  test('an empty colour, icon, name and note are carried as written', () {
    final place = itineraryWaypoints([
      _waypoint('empty', color: '', icon: '', name: '', description: ''),
    ]).single;
    expect(place.color, '');
    expect(place.glyph, rest_schema.WaypointIcon(''));
    expect(place.name, '');
    expect(place.details?.description, '');
  });

  test("a cut-off is the wire's DateTime, the instant it names", () {
    final cutoff = DateTime.utc(2026, 7, 1, 6);
    final place = itineraryWaypoints([
      _waypoint(
        'cutoff',
        timing: rest_schema.WaypointTiming()..cutoff_at = cutoff,
      ),
    ]).single;
    expect(place.details?.timing?.cutoffAt, cutoff);
    expect(place.details?.timing?.cutoffAt?.isUtc, isTrue);
  });

  // `geo.data.itinerary-waypoints`: a web address is the text the wire sent, as the client's `Url`
  // keeps it, never rewritten, an address with no scheme included.
  test('a web address is the text the wire sent', () {
    final place = itineraryWaypoints([
      _waypoint(
        'refuge',
        contact: rest_schema.WaypointContact.fromJson({
          'website': 'HTTPS://Refuge.Example:443/a/../%7e',
          'booking_url': 'https://refuge.example/sale-50%-off',
        }),
        media: rest_schema.WaypointMedia.fromJson({
          'photos': [
            {'url': 'https://réfuge.example/a b.jpg'},
          ],
          'links': [
            {'label': 'Topo', 'url': 'refuge.example/topo'},
          ],
        }),
      ),
    ]).single;

    expect(
      place.details?.contact?.website,
      'HTTPS://Refuge.Example:443/a/../%7e',
    );
    expect(
      place.details?.contact?.bookingUrl,
      'https://refuge.example/sale-50%-off',
    );
    expect(
      place.details?.media?.photos?.single.url,
      'https://réfuge.example/a b.jpg',
    );
    expect(place.details?.media?.links?.single.url, 'refuge.example/topo');
  });
}
