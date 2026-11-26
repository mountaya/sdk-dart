import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/edit/contracts/edit_snap.dart';
import 'package:mountaya_elements_flutter/src/edit/contracts/screen_projection.dart';
import 'package:mountaya_elements_flutter/src/edit/rules/snap_to_active_segments.dart';

/// The projection `map.edit.snap` states: a longitude an x and a latitude a
/// y, one degree one pixel.
final ScreenProjection _identity = ScreenProjection(
  point: (position) => position,
  position: (point) => point,
);

void main() {
  test('of two edges at one distance the first in line order, then in edge '
      'order, takes the point', () {
    // Two lines 10 pixels either side of the pointer.
    expect(
      snapToActiveSegments(
        [50, 20],
        const [
          [
            [0, 30],
            [100, 30],
          ],
          [
            [0, 10],
            [100, 10],
          ],
        ],
        _identity,
      ),
      const EditSnap([50, 30], isSnapped: true),
    );
    // One line folding back on itself, its two edges 10 pixels either side.
    expect(
      snapToActiveSegments(
        [50, 20],
        const [
          [
            [0, 10],
            [100, 10],
            [100, 30],
            [0, 30],
          ],
        ],
        _identity,
      ),
      const EditSnap([50, 10], isSnapped: true),
    );
  });

  test('a position missing a coordinate reads it as 0', () {
    expect(
      snapToActiveSegments(
        [50],
        const [
          [
            [0],
            [100, 0],
          ],
        ],
        _identity,
      ),
      const EditSnap([50, 0], isSnapped: true),
    );
  });

  test('a pointer that names no place is left where it is', () {
    final snap = snapToActiveSegments(
      [double.nan, 20],
      const [
        [
          [0, 10],
          [100, 10],
        ],
      ],
      _identity,
    );
    expect(snap.isSnapped, isFalse);
    expect(snap.position[0], isNaN);
    expect(snap.position[1], 20);
  });

  test('an edge from a vertex that names no place is never the nearest', () {
    expect(
      snapToActiveSegments(
        [50, 12],
        const [
          [
            [double.nan, 12],
            [50, 12],
          ],
          [
            [0, 40],
            [100, 40],
          ],
          [
            [0, 30],
            [100, 30],
          ],
        ],
        _identity,
      ),
      const EditSnap([50, 30], isSnapped: true),
    );
  });

  test('an edge of no length is its start', () {
    expect(
      snapToActiveSegments(
        [10, 40],
        const [
          [
            [10, 10],
            [10, 10],
          ],
        ],
        _identity,
      ),
      const EditSnap([10, 10], isSnapped: true),
    );
  });

  test('a point left keeps the pointer as given, its altitude included, and '
      'one moved is the projection\'s longitude and latitude', () {
    const line = <List<List<double>>>[
      [
        [0, 10, 1500],
        [100, 10, 1600],
      ],
    ];
    expect(
      snapToActiveSegments([50, 60, 1234], line, _identity),
      const EditSnap([50, 60, 1234], isSnapped: false),
    );
    expect(
      snapToActiveSegments([50, 20, 1234], line, _identity),
      const EditSnap([50, 10], isSnapped: true),
    );
  });

  test('no line reads no projection', () {
    var reads = 0;
    final counting = ScreenProjection(
      point: (position) {
        reads += 1;
        return position;
      },
      position: (point) {
        reads += 1;
        return point;
      },
    );
    expect(
      snapToActiveSegments([50, 12], const [], counting),
      const EditSnap([50, 12], isSnapped: false),
    );
    expect(reads, 0);
  });
}
