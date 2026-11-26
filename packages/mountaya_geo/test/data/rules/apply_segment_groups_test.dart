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

/// `geo.data.segment-groups` sums figures well within any integer; this holds
/// the edge `CONTRACT-GAPS.md` answers past them, the platform's `int` wrapping
/// as `sdk-swift`'s 64-bit `Int` wraps.
void main() {
  test(
    "a group's summed whole figures past 64 bits wrap rather than throw",
    () {
      final group = rest_schema.ItinerarySegmentGroup.fromJson({
        'color': '#3b82f6',
        'created_at': '1970-01-01T00:00:00Z',
        'created_by': {'id': 'user'},
        'id': 'group',
        'itinerary_id': 'itinerary',
        'name': 'Group',
        'revision': 1,
        'speed': null,
      });
      final projected = applySegmentGroups(
        [
          _segment({
            'ascent': _largestInt,
            'descent': 1,
            'group_id': 'group',
            'id': 'first',
          }),
          _segment({
            'ascent': 1,
            'descent': _largestInt,
            'group_id': 'group',
            'id': 'second',
          }),
        ],
        [group],
      );
      expect(projected, hasLength(1));
      expect(projected.single.ascent, -_largestInt - 1);
      expect(projected.single.descent, -_largestInt - 1);
    },
  );
}
