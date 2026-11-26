import 'dart:math' as math;

import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// A series of samples at [distances] in meters, each at the altitude of the same index in
/// [elevations].
ElevationSeries _series(List<double> distances, List<double> elevations) =>
    ElevationSeries(
      points: [
        for (var index = 0; index < distances.length; index++)
          ElevationPoint(
            distance: distances[index],
            elevation: elevations[index],
            lngLat: [6.86, 45.92],
            index: index,
          ),
      ],
      totalDistance: distances.last,
      minElevation: elevations.reduce(math.min),
      maxElevation: elevations.reduce(math.max),
    );

/// The angle, in degrees, of a rise over a run.
double _degrees(double rise, double run) =>
    math.atan(rise / run) * 180 / math.pi;

/// `geo.profile.totals`'s cases sit away from the threshold and space their samples wider than the
/// window; these hold the edges `CONTRACT-GAPS.md` answers.
void main() {
  test('a rise or a fall of exactly the threshold is counted', () {
    final totals = profileTotals(_series([0, 1000, 2000], [1000, 1005, 1000]));
    expect(totals.ascent, 5);
    expect(totals.descent, 5);
  });

  test('a rise or a fall short of the threshold is noise', () {
    final totals = profileTotals(
      _series([0, 1000, 2000], [1000, 1004.99, 1000]),
    );
    expect(totals.ascent, 0);
    expect(totals.descent, 0);
  });

  test(
    'the steepest grade of a series that only descends is 0, never under it',
    () {
      final totals = profileTotals(_series([0, 500, 1000], [1500, 1400, 1200]));
      expect(totals.gradeMax, 0);
    },
  );

  test('a series shorter than the window is measured end to end', () {
    final totals = profileTotals(_series([0, 50], [1000, 1005]));
    expect(totals.gradeMax, closeTo(_degrees(5, 50), 1e-9));
  });

  test('samples closer than the window are read across its full width', () {
    // Ten meters of rise in the first ten meters, then flat: the steepest hundred meters rise
    // ten, never the 45 degrees two samples ten meters apart would give.
    final totals = profileTotals(
      _series([0, 10, 100, 200], [1000, 1010, 1010, 1010]),
    );
    expect(totals.gradeMax, closeTo(_degrees(10, 100), 1e-9));
  });

  test(
    'the window is one constant, and the narrowest range is clampRange\'s',
    () {
      expect(gradeWindowMeters, 100);
      expect(elevationNoiseThresholdMeters, 5);
      expect(
        clampRange(const ProfileRange(from: 0, to: 10), 1000).to,
        minRangeSpanMeters,
      );
    },
  );
}
