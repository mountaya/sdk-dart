import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/cursor_marker_target.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/geometry_slot.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/leg_emphasis_target.dart';
import 'package:mountaya_elements_flutter/src/map/contracts/map_marker.dart';
import 'package:mountaya_elements_flutter/src/renderer/contracts/map_target.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/map_link.dart';

/// A map recording each call an element makes of it.
final class _Recorded implements CursorMarkerTarget, LegEmphasisTarget {
  final List<String> calls = [];

  @override
  void addMarker(MapMarker marker) => calls.add('add ${marker.position}');

  @override
  void editMarker(
    String id, {
    List<double>? position,
    String? color,
    String? glyph,
    String? label,
  }) => calls.add('edit $position');

  @override
  void removeMarker(String id) => calls.add('remove');

  @override
  void setGeometry(
    GeoJsonGeometry? geometry,
    GeometrySlot slot, {
    String? color,
  }) => calls.add('light');

  @override
  void clearGeometry(GeometrySlot slot) => calls.add('clear');
}

const GeoJsonLineString _leg = GeoJsonLineString([
  [6.0, 45.0],
  [6.01, 45.0],
]);

void main() {
  testWidgets('moves its marker by its position and lights a leg once', (
    tester,
  ) async {
    final map = _Recorded();
    MapLink('cursor')
      ..write(
        const MapTarget(lngLat: [6.0, 45.0], stretch: _leg, stretchKey: 'a'),
        map,
        map,
      )
      ..write(
        const MapTarget(lngLat: [6.005, 45.0], stretch: _leg, stretchKey: 'a'),
        map,
        map,
      )
      ..write(const MapTarget(), map, map);
    expect(map.calls, [
      'add [6.0, 45.0]',
      'light',
      'edit [6.005, 45.0]',
      'remove',
      'clear',
    ]);
  });

  testWidgets('folds the targets of one frame into one write', (tester) async {
    final map = _Recorded();
    final link = MapLink('cursor');
    for (final lng in [6.0, 6.002, 6.004]) {
      link.schedule(MapTarget(lngLat: [lng, 45.0]), map, map);
    }
    expect(map.calls, isEmpty);
    await tester.pump();
    expect(map.calls, ['add [6.004, 45.0]']);
  });

  testWidgets('takes down only what it wrote, and drops what it owes', (
    tester,
  ) async {
    final map = _Recorded();
    final link = MapLink('cursor')..release(map, map);
    expect(map.calls, isEmpty);
    link
      ..schedule(const MapTarget(lngLat: [6.0, 45.0]), map, map)
      ..release(map, map);
    await tester.pump();
    expect(map.calls, isEmpty);
  });

  test('points where it is told once, and a disabled link only lets go', () {
    final link = MapLink('cursor');
    expect(link.point('a'), isTrue);
    expect(link.pointed, 'a');
    expect(link.point('a'), isFalse);
    expect(link.point('b', isEnabled: false), isFalse);
    expect(link.pointed, 'a');
    expect(link.point(null, isEnabled: false), isTrue);
    expect(link.pointed, isNull);
    expect(link.point(null), isFalse);
  });

  test('a release points at nothing', () {
    final map = _Recorded();
    final link = MapLink('cursor')..point(3);
    link.release(map, map);
    expect(link.pointed, isNull);
  });
}
