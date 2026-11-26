import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';

void main() {
  conformance('geo.readout.rows', (c) {
    expectAgrees({
      'copyDecimals': readoutCopyDecimals,
      'detailZoom': readoutDetailZoom,
      'overlayReadouts': {
        for (final MapEntry(:key, :value) in overlayReadouts.entries)
          key: {
            'measure': value.measure.id,
            if (value.scale != 1) 'scale': value.scale,
            'pace': ?value.pace,
          },
      },
      'poiCategories': poiTileCategories,
      'zoneLevelColors': zoneLevelColors,
      'zoneLevelFallback': zoneLevelFallback,
    }, c.fixture.constants);
    final input = c.inputMap;
    final terrain = input['terrain'] as Map<String, Object?>?;
    final poi = input['poi'] as Map<String, Object?>?;
    final zone = input['zone'] as Map<String, Object?>?;
    final overlay = input['overlay'] as Map<String, Object?>?;
    final band = input['band'] as Map<String, Object?>?;
    final instant = input['instant'] as num?;
    final rows = readoutRows(
      position: [
        for (final value in input['position'] as List<Object?>)
          (value as num).toDouble(),
      ],
      zoom: (input['zoom'] as num).toDouble(),
      terrain: terrain == null
          ? null
          : TerrainReading(
              elevation: (terrain['elevation'] as num).toDouble(),
              slope: (terrain['slope'] as num?)?.toDouble(),
              aspect: (terrain['aspect'] as num?)?.toDouble(),
            ),
      poi: poi == null
          ? null
          : ReadoutPoi(
              name: poi['name'] as String,
              category: poi['category'] as String,
            ),
      zone: zone == null
          ? null
          : ReadoutZone(
              name: zone['name'] as String,
              description: zone['description'] as String,
              level: rest_schema.ZoneLevel(zone['level'] as String),
              startAt: zone['startAt'] as int?,
              endAt: zone['endAt'] as int?,
            ),
      overlay: overlay == null
          ? null
          : ReadoutOverlay(
              slug: overlay['slug'] as String,
              name: overlay['name'] as String,
              vector: overlay['vector'] as bool,
            ),
      bandMin: (band?['min'] as num?)?.toDouble(),
      bandMax: (band?['max'] as num?)?.toDouble(),
      instant: instant == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(instant.toInt(), isUtc: true),
    );
    expectAgrees(
      {
        'rows': [for (final row in rows) _row(row)],
      },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}

Map<String, Object?> _row(ReadoutRow row) => switch (row) {
  ReadoutPoiRow(:final name, :final category, :final label) => {
    'category': category,
    'label': label,
    'name': name,
    'row': row.row,
  },
  ReadoutBandRow() => {
    'measure': row.measure.id,
    'overlay': row.overlay,
    'pace': row.pace,
    'row': row.row,
    'time': row.time == null ? null : _moment(row.time),
    'values': row.values,
    'word': row.word,
  },
  ReadoutTerrainRow(:final readings) => {
    'readings': [
      for (final reading in readings)
        {
          if (reading.cardinal case final cardinal?) 'cardinal': cardinal.id,
          'cardinalWord': ?reading.cardinalWord,
          'color': ?reading.color,
          'reading': reading.kind.id,
          'value': reading.value,
          'word': reading.word,
        },
    ],
    'row': row.row,
  },
  ReadoutInstantRow() => {..._moment(row), 'row': row.row},
  ReadoutCoordinatesRow(:final text, :final copy, :final word) => {
    'copy': copy,
    'row': row.row,
    'text': text,
    'word': word,
  },
  ReadoutZoomInRow(:final word) => {'row': row.row, 'word': word},
  ReadoutZoneRow() => {
    'color': row.color,
    'description': row.description,
    'level': row.level,
    'levelWord': row.levelWord,
    'name': row.name,
    'row': row.row,
    'window': switch (row.window) {
      null => null,
      final window => {
        'end': window.end?.millisecondsSinceEpoch,
        'start': window.start?.millisecondsSinceEpoch,
        'word': window.word,
      },
    },
    'word': row.word,
  },
};

Map<String, Object?> _moment(ReadoutInstantRow? row) => {
  'moment': row?.moment.millisecondsSinceEpoch,
  'word': row?.word,
};
