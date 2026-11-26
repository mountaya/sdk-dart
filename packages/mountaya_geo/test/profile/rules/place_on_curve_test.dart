import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.profile.curve-placement` places waypoints given at a distance; these
/// cases place one given on the ground, which `resolveWaypoints` finds on the
/// line, as an itinerary's own waypoints are given.
void main() {
  const domain = ElevationDomain(min: 1000, max: 1500);
  const line = GeoJsonLineString([
    [6, 45, 1000],
    [6, 45.002, 1200],
    [6, 45.004, 1400],
    [6, 45.002, 1200],
    [6, 45, 1000],
  ]);

  test('a place passed twice is placed at each pass, keyed by its passes', () {
    final looped = buildElevationSeries(line);
    const hut = ProfilePlace(
      placement: ProfileWaypointAtPosition(id: 'hut', position: [6, 45.001]),
      name: 'Hut',
    );
    final placement = placeOnCurve(
      looped,
      line,
      domain,
      ProfileRange(from: 0, to: looped.totalDistance),
      [hut],
    );

    expect(
      [for (final divider in placement.dividers) divider.key],
      ['hut#0', 'hut#1'],
    );
    expect(placement.dividers[0].x, closeTo(12.5, 0.001));
    expect(placement.dividers[1].x, closeTo(87.5, 0.001));
    expect(placement.pins, hasLength(2));
    expect(placement.pins[0].altitude, closeTo(1100, 1e-6));
  });

  test('a place far from the line is not placed', () {
    final looped = buildElevationSeries(line);
    final placement = placeOnCurve(
      looped,
      line,
      domain,
      ProfileRange(from: 0, to: looped.totalDistance),
      const [
        ProfilePlace(
          placement: ProfileWaypointAtPosition(
            id: 'elsewhere',
            position: [7.5, 46.5],
          ),
          name: 'Elsewhere',
        ),
      ],
    );

    expect(placement.pins, isEmpty);
    expect(placement.dividers, isEmpty);
    expect(placement.cutoffs, isEmpty);
  });

  test('a cut-off is carried as the instant it is', () {
    final cutoff = DateTime.utc(2026, 8, 29, 10, 30);
    final placement = placeOnCurve(
      buildElevationSeries(line),
      null,
      domain,
      const ProfileRange(from: 0, to: 1000),
      [
        ProfilePlace(
          placement: const ProfileWaypointAtDistance(id: 'gate', distance: 250),
          details: WaypointDetails(
            timing: WaypointDetailsTiming(cutoffAt: cutoff),
          ),
        ),
      ],
    );

    expect(placement.cutoffs.single.cutoffAt, cutoff);
    expect(
      placement.dividers,
      isEmpty,
      reason: 'a bare marker divides nothing',
    );
  });
}
