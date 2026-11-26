import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A line of 774 meters, which no waypoint here is placed along by its position.
final GeoJsonLineString _line = GeoJsonLineString([
  [6.86, 45.85],
  [6.87, 45.85],
]);

/// `geo.profile.resolve-waypoints` lists waypoints of distinct ids at distances that are numbers;
/// these hold the two edges `CONTRACT-GAPS.md` answers past them, as both native SDKs answer them.
void main() {
  test(
    'two waypoints of one id are two, keyed by the passes of that id across both',
    () {
      const later = ProfileWaypointAtDistance(id: 'hut', distance: 300);
      const earlier = ProfileWaypointAtDistance(id: 'hut', distance: 100);
      final placed = resolveWaypoints(_line, const [later, earlier]);

      expect([for (final waypoint in placed) waypoint.key], ['hut#0', 'hut#1']);
      expect(identical(placed[0].waypoint, earlier), isTrue);
      expect(placed[0].distance, 100);
      expect(identical(placed[1].waypoint, later), isTrue);
      expect(placed[1].distance, 300);
    },
  );

  test('a distance that is no number places nothing', () {
    final placed = resolveWaypoints(_line, const [
      ProfileWaypointAtDistance(id: 'hut', distance: double.nan),
      ProfileWaypointAtDistance(id: 'col', distance: 100),
    ]);

    expect([for (final waypoint in placed) waypoint.key], ['col#0']);
  });
}
