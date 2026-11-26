/// The profile's tables, cards and chips: the `geo.profile.*` capabilities that
/// state an itinerary's legs and places as rows, cells, chips, stacks and
/// cards, and the readings beside them.
///
/// The series, figures and chart are `profile_series_test.dart`'s.
library;

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/rest_schema.dart' show Language;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

Map<String, Object?> _object(Object? json, String what) => switch (json) {
  final Map<String, Object?> map => map,
  _ => fail('`$what` is not an object: $json'),
};

List<Object?> _list(Object? json, String what) => switch (json) {
  final List<Object?> list => list,
  _ => fail('`$what` is not a list: $json'),
};

List<Object?> _listOrEmpty(Object? json, String what) =>
    json == null ? const [] : _list(json, what);

double _number(Object? json, String what) => switch (json) {
  final num value => value.toDouble(),
  _ => fail('`$what` is not a number: $json'),
};

double? _numberOrNull(Object? json, String what) =>
    json == null ? null : _number(json, what);

int? _wholeOrNull(Object? json, String what) => switch (json) {
  null => null,
  final int value => value,
  final double value when value == value.roundToDouble() => value.toInt(),
  _ => fail('`$what` is not a whole number: $json'),
};

int _whole(Object? json, String what) =>
    _wholeOrNull(json, what) ?? fail('`$what` is absent');

String _text(Object? json, String what) => switch (json) {
  final String value => value,
  _ => fail('`$what` is not text: $json'),
};

String? _textOrNull(Object? json, String what) =>
    json == null ? null : _text(json, what);

bool? _flagOrNull(Object? json, String what) => switch (json) {
  null => null,
  final bool value => value,
  _ => fail('`$what` is not a flag: $json'),
};

List<String> _texts(Object? json, String what) => [
  for (final item in _listOrEmpty(json, what)) _text(item, what),
];

/// Holds every constant [published] names to the one the fixture declares, so
/// a fixture that moves a constant fails here rather than being read past.
void _hold(FixtureCase c, Map<String, Object?> published) {
  final declared = c.fixture.constants ?? const <String, Object?>{};
  for (final MapEntry(:key, :value) in published.entries) {
    expectAgrees(value, declared[key], reason: 'the declared `$key`');
  }
}

/// The member [key] of the input of [c], a list of ids read through [read],
/// or `null` where the case leaves it out and the default stands.
List<T>? _asked<T>(
  FixtureCase c,
  String key,
  List<T> values,
  String Function(T) id,
) {
  final written = c.inputMap[key];
  if (written == null) return null;
  return [
    for (final item in _list(written, key))
      values.firstWhere(
        (value) => id(value) == item,
        orElse: () => fail('`$item` is no member of `$key`'),
      ),
  ];
}

ElevationSeries _series(Object? json) {
  final series = _object(json, 'series');
  final read = ElevationSeries(
    points: [
      for (final item in _list(series['points'], 'points'))
        _elevationPoint(_object(item, 'a point')),
    ],
    totalDistance: _number(series['totalDistance'], 'totalDistance'),
    minElevation: _numberOrNull(series['minElevation'], 'minElevation'),
    maxElevation: _numberOrNull(series['maxElevation'], 'maxElevation'),
  );
  if (read.hasElevation != series['hasElevation']) {
    fail('`hasElevation` disagrees with the points the series holds');
  }
  return read;
}

ElevationPoint _elevationPoint(Map<String, Object?> point) => ElevationPoint(
  distance: _number(point['distance'], 'distance'),
  elevation: _number(point['elevation'], 'elevation'),
  lngLat: [
    for (final value in _list(point['lngLat'], 'lngLat'))
      _number(value, 'lngLat'),
  ],
  index: _whole(point['index'], 'index'),
);

GeoJsonGeometry? _geometry(Object? json) =>
    json == null ? null : GeoJsonGeometry.fromJson(json);

UnitPreferences _units(Object? json) {
  final units = _object(json, 'units');
  return UnitPreferences(
    language: _text(units['language'], 'language'),
    length: UnitLength(_textOrNull(units['length'], 'length') ?? 'metric'),
  );
}

/// The caller's formatter a case states by what it answers, at [key], or
/// `null` where it states none.
String Function(DateTime)? _formatter(Map<String, Object?> input, String key) {
  final moment = _textOrNull(input[key], key);
  if (moment == null) return null;
  return (_) => moment;
}

/// A stretch's stated `metrics`, any of its ten figures.
ItinerarySegmentRowMetrics _rowMetrics(Object? json) {
  final metrics = _object(json, 'metrics');
  return ItinerarySegmentRowMetrics(
    distance: _numberOrNull(metrics['distance'], 'distance'),
    sectionDistance: _numberOrNull(
      metrics['sectionDistance'],
      'sectionDistance',
    ),
    ascent: _numberOrNull(metrics['ascent'], 'ascent'),
    descent: _numberOrNull(metrics['descent'], 'descent'),
    sectionAscent: _numberOrNull(metrics['sectionAscent'], 'sectionAscent'),
    sectionDescent: _numberOrNull(metrics['sectionDescent'], 'sectionDescent'),
    altitudeMin: _numberOrNull(metrics['altitudeMin'], 'altitudeMin'),
    altitudeMax: _numberOrNull(metrics['altitudeMax'], 'altitudeMax'),
    duration: _numberOrNull(metrics['duration'], 'duration'),
    difficulty: switch (_textOrNull(metrics['difficulty'], 'difficulty')) {
      final String difficulty => rest_schema.TrailDifficultyType(difficulty),
      null => null,
    },
  );
}

Map<String, Object?> _rowMetricsJson(ItinerarySegmentRowMetrics metrics) => {
  'altitudeMax': metrics.altitudeMax,
  'altitudeMin': metrics.altitudeMin,
  'ascent': metrics.ascent,
  'descent': metrics.descent,
  'difficulty': metrics.difficulty,
  'distance': metrics.distance,
  'duration': metrics.duration,
  'sectionAscent': metrics.sectionAscent,
  'sectionDescent': metrics.sectionDescent,
  'sectionDistance': metrics.sectionDistance,
};

/// What a place records, as `geo.data.itinerary-waypoints` reads it: its
/// services, its description, its timing, its contact and its fields, `null`
/// where the case states none.
WaypointDetails? _details(Object? json) {
  if (json == null) return null;
  final details = _object(json, 'details');
  final timing = details['timing'];
  final contact = details['contact'];
  return WaypointDetails(
    amenities: details['amenities'] == null
        ? null
        : [
            for (final amenity in _texts(details['amenities'], 'amenities'))
              rest_schema.WaypointAmenity(amenity),
          ],
    description: _textOrNull(details['description'], 'description'),
    timing: timing == null
        ? null
        : WaypointDetailsTiming(
            cutoffAt: switch (_textOrNull(
              _object(timing, 'timing')['cutoffAt'],
              'cutoffAt',
            )) {
              final String instant => DateTime.parse(instant),
              null => null,
            },
            stopDuration: _wholeOrNull(
              _object(timing, 'timing')['stopDuration'],
              'stopDuration',
            ),
          ),
    contact: contact == null ? null : _contact(_object(contact, 'contact')),
    properties: details['properties'] == null
        ? null
        : [
            for (final item in _list(details['properties'], 'properties'))
              _property(item),
          ],
  );
}

WaypointDetailsContact _contact(Map<String, Object?> contact) =>
    WaypointDetailsContact(
      address: _textOrNull(contact['address'], 'address'),
      bookingUrl: _textOrNull(contact['bookingUrl'], 'bookingUrl'),
      email: _textOrNull(contact['email'], 'email'),
      openingHours: _textOrNull(contact['openingHours'], 'openingHours'),
      phone: _textOrNull(contact['phone'], 'phone'),
      website: _textOrNull(contact['website'], 'website'),
    );

/// One custom field, its `format` where it declares one.
WaypointDetailsProperty _property(Object? json) {
  final field = _object(json, 'a field');
  return WaypointDetailsProperty(
    key: _text(field['key'], 'key'),
    label: _text(field['label'], 'label'),
    value: _text(field['value'], 'value'),
    format: switch (_textOrNull(field['format'], 'format')) {
      final String format => rest_schema.WaypointPropertyFormat(format),
      null => null,
    },
  );
}

/// A written field, its `href` only where it links.
Map<String, Object?> _fieldJson(WaypointField field) => {
  'key': field.key,
  'label': field.label,
  'value': field.value,
  'href': ?field.href,
};

/// A waypoint a profile fixture writes: its id, placed at its `distance` or
/// its `lngLat`, with its name, glyph, flags, stated metrics and details where
/// it states them.
ProfilePlace _place(Object? json) {
  final place = _object(json, 'a waypoint');
  final id = _text(place['id'], 'id');
  final ProfileWaypoint placement = place['lngLat'] == null
      ? ProfileWaypointAtDistance(
          id: id,
          distance: _number(place['distance'], 'distance'),
        )
      : ProfileWaypointAtPosition(
          id: id,
          position: [
            for (final value in _list(place['lngLat'], 'lngLat'))
              _number(value, 'lngLat'),
          ],
        );
  return ProfilePlace(
    placement: placement,
    name: _textOrNull(place['name'], 'name'),
    glyph: switch (_textOrNull(place['glyph'], 'glyph')) {
      final String glyph => rest_schema.WaypointIcon(glyph),
      null => null,
    },
    divides: _flagOrNull(place['divides'], 'divides'),
    isPinned: _flagOrNull(place['pin'], 'pin') ?? true,
    metrics: place['metrics'] == null ? null : _rowMetrics(place['metrics']),
    details: _details(place['details']),
  );
}

/// A segment row as `geo.profile.segment-rows` states one.
ItinerarySegmentRow _segmentRow(Object? json) {
  final row = _object(json, 'row');
  return ItinerarySegmentRow(
    key: _text(row['key'], 'key'),
    id: _text(row['id'], 'id'),
    name: _text(row['name'], 'name'),
    index: _whole(row['index'], 'index'),
    from: _number(row['from'], 'from'),
    to: _number(row['to'], 'to'),
    metrics: _rowMetrics(row['metrics']),
    memberIds: _texts(row['memberIds'], 'memberIds'),
    color: _textOrNull(row['color'], 'color'),
  );
}

Map<String, Object?> _segmentRowJson(ItinerarySegmentRow row) => {
  'from': row.from,
  'id': row.id,
  'index': row.index,
  'key': row.key,
  'metrics': _rowMetricsJson(row.metrics),
  'name': row.name,
  'to': row.to,
  'color': ?row.color,
  if (row.memberIds.isNotEmpty) 'memberIds': row.memberIds,
};

/// A waypoint row as `geo.profile.waypoint-rows` states one, with its
/// place's details.
ItineraryWaypointRow _waypointRow(Object? json) {
  final row = _object(json, 'row');
  final metrics = _object(row['metrics'], 'metrics');
  final to = _number(row['to'], 'to');
  return ItineraryWaypointRow(
    key: _text(row['key'], 'key'),
    place: ProfilePlace(
      placement: ProfileWaypointAtDistance(
        id: _text(row['id'], 'id'),
        distance: to,
      ),
      name: _textOrNull(row['name'], 'name'),
      glyph: switch (_textOrNull(row['glyph'], 'glyph')) {
        final String glyph => rest_schema.WaypointIcon(glyph),
        null => null,
      },
      details: _details(row['details']),
    ),
    index: _whole(row['index'], 'index'),
    from: _number(row['from'], 'from'),
    to: to,
    metrics: ItineraryWaypointRowMetrics(
      distance: _number(metrics['distance'], 'distance'),
      sectionDistance: _numberOrNull(
        metrics['sectionDistance'],
        'sectionDistance',
      ),
      ascent: _numberOrNull(metrics['ascent'], 'ascent'),
      descent: _numberOrNull(metrics['descent'], 'descent'),
      sectionAscent: _numberOrNull(metrics['sectionAscent'], 'sectionAscent'),
      sectionDescent: _numberOrNull(
        metrics['sectionDescent'],
        'sectionDescent',
      ),
      altitude: _numberOrNull(metrics['altitude'], 'altitude'),
    ),
  );
}

/// The elements' scope whose every word of the `amenities` and
/// `waypointCard` sections is its own path, `waypointCard.phone`, so a text
/// read through it names its word.
final ElementsScope _referencedScope = scopeOf(
  ElementsScope.standard,
  ElementsScopeStatement(
    words: WordOverrides.bySection({
      for (final section in ['amenities', 'waypointCard'])
        section: _referenced(WordBundle.elements.english[section], section),
    }),
  ),
);

/// A section of words with every word replaced by its path.
Object? _referenced(Object? words, String path) => switch (words) {
  final Map<String, Object?> members => {
    for (final MapEntry(:key, :value) in members.entries)
      key: _referenced(value, '$path.$key'),
  },
  _ => path,
};

/// A text read through [_referencedScope]: `{word}` where it is a word's
/// path, else `{value}`, the text itself.
Map<String, Object?> _wordJson(String text) {
  final isPath = RegExp(
    r'^(amenities|waypointCard)\.[A-Za-z-]+$',
  ).hasMatch(text);
  return {(isPath ? 'word' : 'value'): text};
}

/// The REST waypoint the details of `geo/waypoint-summary.json` describe, a
/// placeholder for every member the wire requires and no rule reads.
///
/// The fixture spells a timing `cutoffAt` and `stopDuration` and a contact
/// `openingHours`, where the wire spells `cutoff_at`, `stop_duration` and
/// `opening_hours`, so the runner reads the fixture's spelling at its edge.
rest_schema.ItineraryWaypoint _summaryWaypoint(Map<String, Object?> details) {
  final timing = details['timing'];
  final contact = details['contact'];
  return rest_schema.ItineraryWaypoint.fromJson({
    'amenities': details['amenities'] ?? const <Object?>[],
    'created_at': '1970-01-01T00:00:00Z',
    'created_by': {'id': 'user'},
    'description': details['description'],
    'id': 'waypoint',
    'itinerary_id': 'itinerary',
    'mode': 'point',
    'position': 0,
    'revision': 1,
    if (timing case final Map<String, Object?> timing)
      'timing': {
        'cutoff_at': ?timing['cutoffAt'],
        'stop_duration': ?timing['stopDuration'],
      },
    if (contact case final Map<String, Object?> contact)
      'contact': {
        'phone': ?contact['phone'],
        'opening_hours': ?contact['openingHours'],
      },
  });
}

/// The clause [template] reads, its one placeholder taken by the value.
String Function(String) _clause(String template) {
  final placeholder = RegExp(r'\{[a-z]+\}');
  if (placeholder.allMatches(template).length != 1 ||
      '{'.allMatches(template).length != 1) {
    fail('the template `$template` does not hold exactly one placeholder');
  }
  return (value) => template.replaceFirst(placeholder, value);
}

void main() {
  conformance('geo.profile.waypoint-summary', (c) {
    final copy = _object(c.fixture.raw['copy'], 'copy');
    final summary = _object(copy['summary'], 'summary');
    final words = WaypointSummaryWords(
      amenities: _text(copy['amenities'], 'amenities'),
      openingHours: _clause(_text(summary['openingHours'], 'openingHours')),
      cutoffAt: _clause(_text(summary['cutoffAt'], 'cutoffAt')),
      stop: _clause(_text(summary['stop'], 'stop')),
    );
    final units = _units(c.fixture.raw['units']);
    final details = _object(c.inputMap['details'], 'details');
    final place = _summaryWaypoint(details);
    final moment = _textOrNull(c.inputMap['cutoffMoment'], 'cutoffMoment');
    final cutoffAt = place.timing?.cutoff_at;
    final formatCutoffAt = moment == null
        ? null
        : (DateTime instant) {
            if (instant != cutoffAt) {
              fail('the formatter is handed $instant, not the cut-off');
            }
            return moment;
          };
    expectAgrees({
      'declaresNothing': waypointDeclaresNothing(place),
      'headline': waypointHeadline(
        place,
        words,
        units,
        formatCutoffAt: formatCutoffAt,
      ),
      'summary': waypointSummary(
        place,
        words,
        units,
        formatCutoffAt: formatCutoffAt,
      ),
    }, c.expect);
  });

  conformance('geo.profile.web-address', (c) {
    final address = _text(c.inputMap['address'], 'address');
    expectAgrees({
      'accepted': isWebAddress(address),
      'linked': linkedWebAddress(address) != null,
    }, c.expect);
  });

  conformance('geo.profile.stat-strip', (c) {
    _hold(c, {
      'defaultStats': [for (final stat in defaultStatStripStats) stat.id],
    });
    final input = c.inputMap;
    final figures = _object(input['characteristics'], 'characteristics');
    String? difficulty(String key) => _textOrNull(figures[key], key);
    final characteristics = ResolvedCharacteristics(
      distance: _numberOrNull(figures['distance'], 'distance'),
      duration: _numberOrNull(figures['duration'], 'duration'),
      ascent: _numberOrNull(figures['ascent'], 'ascent'),
      descent: _numberOrNull(figures['descent'], 'descent'),
      altitudeMin: _numberOrNull(figures['altitudeMin'], 'altitudeMin'),
      altitudeMax: _numberOrNull(figures['altitudeMax'], 'altitudeMax'),
      slopeMin: _numberOrNull(figures['slopeMin'], 'slopeMin'),
      slopeMax: _numberOrNull(figures['slopeMax'], 'slopeMax'),
      trailDifficultyMin: switch (difficulty('trailDifficultyMin')) {
        final String value => rest_schema.TrailDifficultyType(value),
        null => null,
      },
      trailDifficultyMax: switch (difficulty('trailDifficultyMax')) {
        final String value => rest_schema.TrailDifficultyType(value),
        null => null,
      },
    );
    final cursor = switch (input['cursor']) {
      null => null,
      final written => StatStripCursor(
        distance: _number(_object(written, 'cursor')['distance'], 'distance'),
        elevation: _number(
          _object(written, 'cursor')['elevation'],
          'elevation',
        ),
        grade: _numberOrNull(_object(written, 'cursor')['grade'], 'grade'),
      ),
    };
    final stats = _asked(c, 'stats', StatStripStat.values, (stat) => stat.id);
    final cells = stats == null
        ? statStripCells(characteristics, cursor)
        : statStripCells(characteristics, cursor, stats: stats);
    expectAgrees([
      for (final cell in cells)
        {'key': cell.stat.id, 'value': cell.difficulty ?? cell.number},
    ], c.expect);
  });

  conformance('geo.profile.cursor-readout', (c) {
    _hold(c, {
      'defaultStats': [for (final stat in defaultReadoutStats) stat.id],
      'elevationNoiseThresholdMeters': elevationNoiseThresholdMeters,
      'gradeWindowMeters': gradeWindowMeters,
    });
    final input = c.inputMap;
    final series = _series(input['series']);
    final point = series.points[_whole(input['index'], 'index')];
    final stretches = [
      for (final item in _listOrEmpty(input['stretches'], 'stretches'))
        ProfileClass(
          from: _number(_object(item, 'a stretch')['from'], 'from'),
          to: _number(_object(item, 'a stretch')['to'], 'to'),
          color: _text(_object(item, 'a stretch')['color'], 'color'),
          label: _text(_object(item, 'a stretch')['name'], 'name'),
        ),
    ];
    final stats = _asked(c, 'stats', ReadoutStat.values, (stat) => stat.id);
    final readout = stats == null
        ? profileReadout(series, point, stretches: stretches)
        : profileReadout(series, point, stats: stats, stretches: stretches);
    expectAgrees(
      {
        'cells': [
          for (final cell in readout.cells)
            {'key': cell.stat.id, 'value': cell.value},
        ],
        'grade': readout.grade,
        'stretch': switch (readout.stretch) {
          final stretch? => {'color': stretch.color, 'name': stretch.label},
          null => null,
        },
      },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.section-chips', (c) {
    _hold(c, {
      'defaultStats': [for (final stat in defaultSectionChipStats) stat.id],
    });
    final leg = _rowMetrics(c.inputMap['leg']);
    final stats = _asked(c, 'stats', SectionChipStat.values, (stat) => stat.id);
    final cells = stats == null
        ? sectionChipCells(leg)
        : sectionChipCells(leg, stats: stats);
    expectAgrees(
      [
        for (final cell in cells) {'key': cell.stat.id, 'value': cell.value},
      ],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.amenity-stacks', (c) {
    _hold(c, {'defaultMax': defaultAmenityStackMax});
    final input = c.inputMap;
    final pins = [
      for (final item in _list(input['places'], 'places'))
        CurvePin(
          key: _text(_object(item, 'a place')['key'], 'key'),
          place: ProfilePlace(
            placement: ProfileWaypointAtDistance(
              id: _text(_object(item, 'a place')['key'], 'key'),
              distance: 0,
            ),
            details: WaypointDetails(
              amenities: [
                for (final amenity in _texts(
                  _object(item, 'a place')['amenities'],
                  'amenities',
                ))
                  rest_schema.WaypointAmenity(amenity),
              ],
            ),
          ),
          distance: 0,
          x: 0,
          y: 0,
          altitude: 0,
        ),
    ];
    final max = _numberOrNull(input['max'], 'max');
    final stacks = max == null
        ? amenityStacks(pins)
        : amenityStacks(pins, max: max);
    expectAgrees([
      for (final stack in stacks)
        {
          'counted': stack.counted,
          'key': stack.pin.key,
          'named': stack.named,
          'shown': stack.shown,
        },
    ], c.expect);
  });

  conformance('geo.profile.segment-rows', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final legs = <ItineraryLeg>[];
    final stated = <String, ItinerarySegmentRowMetrics>{};
    for (final item in _list(input['segments'], 'segments')) {
      final segment = _object(item, 'a segment');
      final id = _text(segment['id'], 'id');
      legs.add(
        ItineraryLeg(
          id: id,
          name: _textOrNull(segment['name'], 'name') ?? '',
          memberIds: _texts(segment['memberIds'], 'memberIds'),
          color: _textOrNull(segment['color'], 'color'),
          geometry: _geometry(segment['geojson']),
        ),
      );
      if (segment['metrics'] case final metrics?) {
        stated[id] = _rowMetrics(metrics);
      }
    }
    final rows = itinerarySegmentRows(
      _series(input['series']),
      legs,
      stated: stated,
    );
    expectAgrees(
      [for (final row in rows) _segmentRowJson(row)],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.waypoint-rows', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final rows = itineraryWaypointRows(
      _series(input['series']),
      _geometry(input['geometry']),
      [for (final item in _list(input['waypoints'], 'waypoints')) _place(item)],
    );
    expectAgrees(
      [
        for (final row in rows)
          {
            'from': row.from,
            'id': row.place.id,
            'index': row.index,
            'key': row.key,
            'metrics': {
              'altitude': row.metrics.altitude,
              'ascent': row.metrics.ascent,
              'descent': row.metrics.descent,
              'distance': row.metrics.distance,
              'sectionAscent': row.metrics.sectionAscent,
              'sectionDescent': row.metrics.sectionDescent,
              'sectionDistance': row.metrics.sectionDistance,
            },
            'to': row.to,
            'name': ?row.place.name,
            'glyph': ?row.place.glyph,
          },
      ],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.segment-table-cells', (c) {
    _hold(c, {
      'defaultColumns': [
        for (final column in defaultSegmentTableColumns) column.id,
      ],
    });
    final row = _segmentRow(c.inputMap['row']);
    final columns =
        _asked(
          c,
          'columns',
          SegmentTableColumn.values,
          (column) => column.id,
        ) ??
        defaultSegmentTableColumns;
    expectAgrees([
      for (final column in columns)
        {'column': column.id, ..._segmentCellJson(segmentRowCell(row, column))},
    ], c.expect);
  });

  conformance('geo.profile.waypoint-table-cells', (c) {
    _hold(c, {
      'defaultColumns': [
        for (final column in defaultWaypointTableColumns) column.id,
      ],
      'fallbackGlyph': waypointFallbackGlyph,
    });
    final input = c.inputMap;
    final row = _waypointRow(input['row']);
    final glyphs =
        GlyphSet.of(
          c.name,
          GlyphSetPaint.stroke,
          markup: {
            for (final glyph in _texts(input['held'], 'held'))
              glyph: '<path d="M0 0h1"/>',
          },
        ) ??
        fail("the case's set cannot be built");
    final units = _units(input['units']);
    final formatCutoffAt = _formatter(input, 'cutoffMoment');
    final columns =
        _asked(
          c,
          'columns',
          WaypointTableColumn.values,
          (column) => column.id,
        ) ??
        defaultWaypointTableColumns;
    expectAgrees([
      for (final column in columns)
        {
          'column': column.id,
          ..._waypointCellJson(
            waypointRowCell(
              row,
              column,
              glyphs,
              units,
              formatCutoffAt: formatCutoffAt,
            ),
          ),
        },
    ], c.expect);
  });

  conformance('geo.profile.amenity-filter', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final reader = scopeOf(
      ElementsScope.standard,
      ElementsScopeStatement(
        language: Language(_text(input['language'], 'language')),
      ),
    );
    final rows = [
      for (final (index, services) in _list(input['places'], 'places').indexed)
        ItineraryWaypointRow(
          key: 'row#$index',
          place: ProfilePlace(
            placement: ProfileWaypointAtDistance(
              id: 'row',
              distance: index.toDouble(),
            ),
            details: WaypointDetails(
              amenities: [
                for (final amenity in _texts(services, 'a place'))
                  rest_schema.WaypointAmenity(amenity),
              ],
            ),
          ),
          index: index,
          from: 0,
          to: index.toDouble(),
          metrics: ItineraryWaypointRowMetrics(distance: index.toDouble()),
        ),
    ];
    var picked = [
      for (final amenity in _texts(input['picked'], 'picked'))
        rest_schema.WaypointAmenity(amenity),
    ];
    if (_textOrNull(input['press'], 'press') case final press?) {
      picked = toggleAmenity(picked, rest_schema.WaypointAmenity(press));
    }
    final filter = amenityFilter(rows, picked, reader);
    expectAgrees({
      'chips': filter.available,
      'picked': picked,
      'rows': [for (final row in filter.shown) row.index],
    }, c.expect);
  });

  conformance('geo.profile.waypoint-card', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final card = waypointCard(
      _details(input['details']),
      _referencedScope,
      _units(input['units']),
      formatCutoffAt: _formatter(input, 'cutoffMoment'),
    );
    Map<String, Object?> line(WaypointCardFactsLine line) => {
      'label': _wordJson(line.label),
      'value': line.value,
      'href': ?line.href,
      if (line.isExternal) 'external': true,
    };
    expectAgrees({
      'contact': [for (final entry in card.contact) line(entry)],
      'fields': [for (final field in card.fields) _fieldJson(field)],
      'services': [
        for (final service in card.services)
          {'amenity': service.amenity, 'name': _wordJson(service.name)},
      ],
      'timing': [for (final entry in card.timing) line(entry)],
    }, c.expect);
  });

  conformance('geo.profile.waypoint-property-value', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final property = _property(input['property']);
    expectAgrees({
      'href': waypointPropertyLink(property),
      'text': waypointPropertyValue(
        property,
        _units(input['units']),
        formatInstant: _formatter(input, 'instantMoment'),
      ),
    }, c.expect);
  });

  conformance('geo.profile.line-between', (c) {
    final input = c.inputMap;
    final line = lineBetween(
      _series(input['series']).points,
      _number(input['from'], 'from'),
      _number(input['to'], 'to'),
    );
    expectAgrees(line?.toJson(), c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.profile.row-match', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final rows = [
      for (final (index, item) in _list(input['rows'], 'rows').indexed)
        ItinerarySegmentRow(
          key: _text(_object(item, 'a row')['id'], 'id'),
          id: _text(_object(item, 'a row')['id'], 'id'),
          name: '',
          index: index,
          from: _number(_object(item, 'a row')['from'], 'from'),
          to: _number(_object(item, 'a row')['to'], 'to'),
          metrics: const ItinerarySegmentRowMetrics(),
          memberIds: _texts(_object(item, 'a row')['memberIds'], 'memberIds'),
        ),
    ];
    if (input.containsKey('distance')) {
      final distance = _number(input['distance'], 'distance');
      expectAgrees(rowAt(rows, distance)?.id, c.expect);
      return;
    }
    final id = _textOrNull(input['id'], 'id');
    expectAgrees(
      rows.where((row) => rowStandsFor(row, id)).firstOrNull?.id,
      c.expect,
    );
  });

  conformance('geo.profile.classification-colors', (c) {
    _hold(c, {
      'surfaces': {
        for (final MapEntry(:key, :value) in surfaceColors.entries)
          key: value.hex,
      },
      'unclassified': unclassifiedColor.hex,
      'wayTypes': {
        for (final MapEntry(:key, :value) in wayTypeColors.entries)
          key: value.hex,
      },
    });
    final input = c.inputMap;
    final value = _text(input['value'], 'value');
    final color = switch (_text(input['kind'], 'kind')) {
      'surface' => surfaceColor(rest_schema.SurfaceType(value)),
      'way-type' => wayTypeColor(rest_schema.WayType(value)),
      final kind => fail('`$kind` is no classification'),
    };
    expectAgrees(color.hex, c.expect);
  });
}

/// [cell] as `geo/profile-segment-table-cells.json` writes it, its column
/// apart.
Map<String, Object?> _segmentCellJson(SegmentRowCell cell) => switch (cell) {
  SegmentRowCellSegment(:final name) => {'name': name},
  SegmentRowCellProfile(:final lit, :final color) => {
    'color': color,
    'lit': {'from': lit.from, 'to': lit.to},
  },
  SegmentRowCellDistance(:final leg, :final total) => {
    'leg': leg,
    'total': total,
  },
  SegmentRowCellElevation(:final ascent, :final descent, :final totalAscent) =>
    {'ascent': ascent, 'descent': descent, 'totalAscent': totalAscent},
  SegmentRowCellAltitude(:final band, :final single) => {
    'band': band == null ? null : {'max': band.max, 'min': band.min},
    'single': single,
  },
  SegmentRowCellDuration(:final seconds) => {'seconds': seconds},
  SegmentRowCellDifficulty(:final text) => {'text': text},
  _ => fail('a cell this runner does not know: $cell'),
};

/// [cell] as `geo/profile-waypoint-table-cells.json` writes it, its column
/// apart.
Map<String, Object?> _waypointCellJson(WaypointRowCell cell) => switch (cell) {
  WaypointRowCellWaypoint(:final glyph, :final name) => {
    'glyph': glyph,
    'label': name == null
        ? {'word': 'profile.unlabelledWaypoint'}
        : {'name': name},
  },
  WaypointRowCellProfile(:final lit) => {
    'lit': {'from': lit.from, 'to': lit.to},
  },
  WaypointRowCellDistance(:final total) => {'total': total},
  WaypointRowCellElevation(:final ascent, :final descent) => {
    'ascent': ascent,
    'descent': descent,
  },
  WaypointRowCellAltitude(:final altitude) => {'altitude': altitude},
  WaypointRowCellAmenities(:final amenities) => {'services': amenities},
  WaypointRowCellCutoff(:final moment) => {'moment': moment},
  WaypointRowCellProperties(:final fields) => {
    'fields': [
      for (final field in fields)
        {'key': field.key, 'label': field.label, 'value': field.value},
    ],
  },
  _ => fail('a cell this runner does not know: $cell'),
};
