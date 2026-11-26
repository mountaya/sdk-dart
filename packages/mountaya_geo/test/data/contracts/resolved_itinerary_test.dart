import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A segment at [position] of [distance] meters graded [grade].
Map<String, Object?> _segment(int position, double distance, String grade) => {
  'created_at': '1970-01-01T00:00:00.000Z',
  'created_by': {'id': 'user'},
  'distance': distance,
  'geojson': {
    'coordinates': [
      [6 + position, 45],
      [6.5 + position, 45],
    ],
    'type': 'LineString',
  },
  'id': 's$position',
  'itinerary_id': 'itin',
  'mode': 'linestring',
  'name': 's$position',
  'position': position,
  'revision': 1,
  'trail_difficulty_info': [
    {'from_index': 0, 'to_index': 1, 'value': grade},
  ],
};

/// A waypoint at [position] planning a stop of [seconds].
Map<String, Object?> _waypoint(int position, int seconds) => {
  'amenities': const <Object?>[],
  'created_at': '1970-01-01T00:00:00.000Z',
  'created_by': {'id': 'user'},
  'geojson': {
    'coordinates': [6 + position, 45],
    'type': 'Point',
  },
  'id': 'w$position',
  'itinerary_id': 'itin',
  'mode': 'point',
  'position': position,
  'revision': 1,
  'timing': {'stop_duration': seconds},
};

/// `geo.data.itinerary-resource` holds every projection of an answer, and no
/// case reads which figures; this holds the answer `CONTRACT-GAPS.md` gives:
/// the whole profile summary, as the native SDKs hold it.
void main() {
  test('the figures are the whole profile summary, its planned stops and its '
      'difficulty range included', () {
    final itinerary = rest_schema.ItineraryWithDetails.fromJson({
      'activity_id': 'hiking',
      'count': {'groups': 0, 'segments': 2, 'waypoints': 2},
      'created_at': '1970-01-01T00:00:00.000Z',
      'created_by': {'id': 'user'},
      'etag': 'etag',
      'groups': const <Object?>[],
      'has_unpublished_changes': false,
      'id': 'itin',
      'is_private': false,
      'is_verified': false,
      'name': 'itin',
      'revision': 1,
      'segments': [
        _segment(1, 1500, 'alpine-hiking'),
        _segment(0, 1000, 'hiking'),
      ],
      'status': 'draft',
      'updated_at': '1970-01-01T00:00:00.000Z',
      'waypoints': [_waypoint(0, 900), _waypoint(1, 600)],
    });
    final characteristics = ResolvedItinerary(itinerary).characteristics;
    expect(
      characteristics,
      profileCharacteristics(
        itinerary.segments,
        waypoints: itinerary.waypoints,
      ),
    );
    expect(characteristics.distance, 2500);
    expect(characteristics.stopDuration, 1500);
    expect(characteristics.trailDifficultyMin, 'hiking');
    expect(characteristics.trailDifficultyMax, 'alpine-hiking');
  });
}
