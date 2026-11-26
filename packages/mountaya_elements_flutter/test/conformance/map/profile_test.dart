/// What a data element writes to the map beside it, its cursor's marker and
/// the leg it points at, run through the published libraries alone.
///
/// `map.profile.cursor-marker` proves showCursorMarker and hideCursorMarker,
/// and `map.profile.emphasis` writeLegEmphasis.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

import 'map_fixtures.dart';

void main() {
  conformance('map.profile.cursor-marker', (c) {
    expectAgrees(c.fixture.constants, {
      'glyph': cursorMarkerGlyph,
      'markerIds': {
        'profile': profileCursorMarkerId,
        'segmentTable': segmentTableCursorMarkerId,
        'waypointTable': waypointTableCursorMarkerId,
      },
    });
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final recorder = _RecordedMarkers(map);
    const ids = {
      'profile': profileCursorMarkerId,
      'segmentTable': segmentTableCursorMarkerId,
      'waypointTable': waypointTableCursorMarkerId,
    };
    final elements = <String, _CursorElement>{};
    for (final written in listOf(c.inputMap['steps'])) {
      final step = objectOf(written);
      final kind = textOf(step['step']);
      if (kind == 'remove') {
        map.removeMarker(textOf(step['id']));
        continue;
      }
      if (kind == 'pin') {
        map.addMarker(
          MapMarker(
            id: textOf(step['id']),
            position: numbersOf(step['lngLat']),
            glyph: 'map-pin',
          ),
        );
        continue;
      }
      final name = textOf(step['element']);
      final id = ids[name] ?? fail('`$name` is no element');
      final element = elements.putIfAbsent(name, () => _CursorElement(id));
      recorder.element = name;
      switch (kind) {
        case 'point':
          element
            ..cursor = numbersOf(step['lngLat'])
            ..show(recorder);
        case 'style':
          if (step['color'] case final String color) element.color = color;
          if (step['glyph'] case final String glyph) element.glyph = glyph;
          if (element.cursor != null) element.show(recorder);
        case 'leave' || 'unmount':
          element.cursor = null;
          hideCursorMarker(recorder, element.pinned, element.id);
          element.pinned = null;
        default:
          fail('`$kind` is no step');
      }
    }
    final markers = [
      for (final marker in map.state.markers)
        {
          'color': marker.color,
          'glyph': marker.glyph,
          'id': marker.id,
          'lngLat': marker.position,
        },
    ];
    map.close();
    expectAgrees({'markers': markers, 'writes': recorder.writes}, c.expect);
  });

  conformance('map.profile.emphasis', (c) {
    final input = c.inputMap;
    final points = [
      for (final written in listOf(objectOf(input['series'])['points']))
        () {
          final point = objectOf(written);
          return ElevationPoint(
            distance: numberOf(point['distance']),
            elevation: numberOf(point['elevation']),
            lngLat: numbersOf(point['lngLat']),
            index: numberOf(point['index']).toInt(),
          );
        }(),
    ];
    final map = MapEngine(mapClient(), geolocation: const InertGeolocation());
    final own = map.geometry(GeometrySlot.emphasis).color;
    final recorder = _RecordedEmphasis(map);
    final lit = <String, bool>{};
    for (final written in listOf(input['steps'])) {
      final step = objectOf(written);
      final name = textOf(step['element']);
      recorder.element = name;
      GeoJsonGeometry? stretch;
      String? color;
      switch (textOf(step['step'])) {
        case 'point':
          stretch = lineBetween(
            points,
            numberOf(step['from']),
            numberOf(step['to']),
          );
          color = step['color'] as String?;
        case 'leave' || 'unmount':
          stretch = null;
        case final other:
          fail('`$other` is no step');
      }
      lit[name] = writeLegEmphasis(
        recorder,
        isLit: lit[name] ?? false,
        stretch: stretch,
        color: color,
      );
    }
    final held = map.geometry(GeometrySlot.emphasis);
    map.close();
    expectAgrees({
      'slot': switch (held.geometry) {
        final geometry? => {
          'color': held.color == own ? null : held.color,
          'geometry': geometry.toJson(),
        },
        null => null,
      },
      'writes': recorder.writes,
    }, c.expect);
  });
}

/// An element whose cursor stands under one marker id.
final class _CursorElement {
  _CursorElement(this.id);

  final String id;
  List<double>? cursor;
  String? color;
  String glyph = cursorMarkerGlyph;
  CursorMarkerPin? pinned;

  void show(CursorMarkerTarget map) {
    final at = cursor;
    if (at == null) return;
    pinned = showCursorMarker(
      map,
      pinned,
      CursorMarkerPoint(id: id, lngLat: at, color: color, glyph: glyph),
    );
  }
}

/// The map's marker calls, each write an element makes recorded.
final class _RecordedMarkers implements CursorMarkerTarget {
  _RecordedMarkers(this.map);

  final MapEngine map;
  String element = '';
  final List<Object?> writes = [];

  @override
  void addMarker(MapMarker marker) {
    map.addMarker(marker);
    writes.add({
      'color': marker.color,
      'element': element,
      'glyph': marker.glyph,
      'id': marker.id,
      'lngLat': marker.position,
      'write': 'add',
    });
  }

  @override
  void editMarker(
    String id, {
    List<double>? position,
    String? color,
    String? glyph,
    String? label,
  }) {
    map.editMarker(
      id,
      position: position,
      color: color,
      glyph: glyph,
      label: label,
    );
    writes.add({
      'element': element,
      'id': id,
      'lngLat': position,
      'write': 'edit',
    });
  }

  @override
  void removeMarker(String id) {
    map.removeMarker(id);
    writes.add({'element': element, 'id': id, 'write': 'remove'});
  }
}

/// The map's emphasis slot calls, each write an element makes recorded.
final class _RecordedEmphasis implements LegEmphasisTarget {
  _RecordedEmphasis(this.map);

  final MapEngine map;
  String element = '';
  final List<Object?> writes = [];

  @override
  void setGeometry(
    GeoJsonGeometry? geometry,
    GeometrySlot slot, {
    String? color,
  }) {
    map.setGeometry(geometry, slot, color: color);
    writes.add({
      'color': color,
      'element': element,
      'geometry': geometry?.toJson(),
      'write': 'set',
    });
  }

  @override
  void clearGeometry(GeometrySlot slot) {
    map.clearGeometry(slot);
    writes.add({'element': element, 'write': 'clear'});
  }
}
