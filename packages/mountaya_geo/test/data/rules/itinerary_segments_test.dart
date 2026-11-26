import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// The wire's segment [id] at [position] in the group [groupId], every member
/// no rule reads a placeholder.
rest_schema.ItinerarySegment _segment(
  String id,
  int position, {
  String? groupId,
}) => rest_schema.ItinerarySegment.fromJson({
  'created_at': '1970-01-01T00:00:00.000Z',
  'created_by': {'id': 'user'},
  'geojson': {
    'coordinates': [
      [6 + position, 45],
      [6.5 + position, 45],
    ],
    'type': 'LineString',
  },
  'group_id': groupId,
  'id': id,
  'itinerary_id': 'itinerary',
  'mode': 'linestring',
  'name': id,
  'position': position,
  'revision': 1,
});

/// The wire's segment group [id].
rest_schema.ItinerarySegmentGroup _group(String id) =>
    rest_schema.ItinerarySegmentGroup.fromJson({
      'color': '#7048e8',
      'created_at': '1970-01-01T00:00:00.000Z',
      'created_by': {'id': 'user'},
      'id': id,
      'itinerary_id': 'itinerary',
      'name': 'Group $id',
      'revision': 1,
      'speed': null,
    });

/// `geo.data.itinerary-segments` names a collapsed leg's members; this holds
/// the edge `CONTRACT-GAPS.md` answers: a leg is collapsed where its group is
/// listed, never by how its id reads.
void main() {
  test("a segment whose own id reads as a group's names no member", () {
    final alone = itinerarySegments([_segment('group:g1', 0)], const []);
    expect(alone.single.id, 'group:g1');
    expect(alone.single.memberIds, isEmpty);

    final beside = itinerarySegments(
      [_segment('group:g1', 0), _segment('s2', 1, groupId: 'g1')],
      [_group('g1')],
    );
    expect([for (final leg in beside) leg.id], ['group:g1', 'group:g1']);
    expect(
      [for (final leg in beside) leg.memberIds],
      [
        isEmpty,
        ['s2'],
      ],
    );
  });
}
