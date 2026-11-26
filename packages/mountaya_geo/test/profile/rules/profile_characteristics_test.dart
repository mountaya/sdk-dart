import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// The REST segment [fields] writes, every other member the type requires a
/// placeholder no rule reads.
rest_schema.ItinerarySegment _segment(Map<String, Object?> fields) =>
    rest_schema.ItinerarySegment.fromJson({
      'created_at': '1970-01-01T00:00:00Z',
      'created_by': {'id': 'user'},
      'id': 'segment',
      'itinerary_id': 'itinerary',
      'mode': 'linestring',
      'name': 'segment',
      'position': 0,
      'revision': 1,
      ...fields,
    });

/// The largest whole number a Dart `int` holds on every host this SDK runs
/// on, 2^63 - 1.
const int _largestInt = 9223372036854775807;

/// `geo.profile.characteristics` sums figures well within any integer; this
/// holds the edge `CONTRACT-GAPS.md` answers past them, the platform's `int`
/// wrapping as `sdk-swift`'s 64-bit `Int` wraps.
void main() {
  test('a summed whole figure past 64 bits wraps rather than throws', () {
    final characteristics = profileCharacteristics([
      _segment({'ascent': _largestInt, 'descent': 1}),
      _segment({'ascent': 1, 'descent': _largestInt}),
    ]);
    expect(characteristics.ascent, -_largestInt - 1);
    expect(characteristics.descent, -_largestInt - 1);
  });

  // `CONTRACT-GAPS.md` asks which grade bounds the difficulty range where two grades of one
  // rank, on two scales, are listed: the first listed holds, as both native SDKs answer it.
  test('of two grades of one rank on two scales, the first listed holds', () {
    Map<String, Object?> graded(List<String> grades) => {
      'trail_difficulty_info': [
        for (final (index, grade) in grades.indexed)
          {'from_index': index, 'to_index': index + 1, 'value': grade},
      ],
    };
    final mountainBikeFirst = profileCharacteristics([
      _segment(graded(['mtb-1', 'hiking'])),
    ]);
    expect(mountainBikeFirst.trailDifficultyMin, 'mtb-1');
    expect(mountainBikeFirst.trailDifficultyMax, 'mtb-1');
    final hikingFirst = profileCharacteristics([
      _segment(graded(['hiking', 'mtb-1'])),
    ]);
    expect(hikingFirst.trailDifficultyMin, 'hiking');
    expect(hikingFirst.trailDifficultyMax, 'hiking');
    final acrossSegments = profileCharacteristics([
      _segment(graded(['mtb-1'])),
      _segment(graded(['hiking'])),
    ]);
    expect(acrossSegments.trailDifficultyMin, 'mtb-1');
    expect(acrossSegments.trailDifficultyMax, 'mtb-1');
  });
}
