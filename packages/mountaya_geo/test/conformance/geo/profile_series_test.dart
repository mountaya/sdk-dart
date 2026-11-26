/// The profile's series, figures and chart: the `geo.profile.*` capabilities
/// that read an elevation series, state its figures and draw it in the
/// profile's square.
///
/// The tables, cards, chips and rows are `profile_tables_test.dart`'s.
library;

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_tool/conformance.dart';
import 'package:test/test.dart';

/// Whether a band's value is the one the case states, as Geo compares one: `NaN` the same as `NaN`
/// and 0 another than -0, the agreement's tolerance aside.
bool _sameValue(Object? a, Object? b) => switch ((a, b)) {
  (final double x, final double y) =>
    x.isNaN || y.isNaN
        ? x.isNaN && y.isNaN
        : x == y && x.isNegative == y.isNegative,
  (final num x, final num y) => _sameValue(x.toDouble(), y.toDouble()),
  _ => a == b,
};

Map<String, Object?> _object(Object? json, String what) => switch (json) {
  final Map<String, Object?> map => map,
  _ => fail('`$what` is not an object: $json'),
};

List<Object?> _list(Object? json, String what) => switch (json) {
  final List<Object?> list => list,
  _ => fail('`$what` is not a list: $json'),
};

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

/// An analysis entry's value as the fixture writes one: a word, or a number
/// read as the `double` the wire's value is, `-0.0` keeping its sign and
/// `NaN` read through the harness's `$number`.
Object _infoValue(Object? json) => switch (json) {
  final String word => word,
  final num number => number.toDouble(),
  _ => fail('an entry\'s value is a word or a number, not $json'),
};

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

/// Holds every constant [published] names to the one the fixture declares, so
/// a fixture that moves a constant fails here rather than being read past.
void _hold(FixtureCase c, Map<String, Object?> published) {
  final declared = c.fixture.constants ?? const <String, Object?>{};
  for (final MapEntry(:key, :value) in published.entries) {
    expectAgrees(value, declared[key], reason: 'the declared `$key`');
  }
}

/// The units whose patterns are CLDR's narrow ones, as Geo's table documents
/// them: the degree sign and a duration's hours and minutes.
///
/// Every other is the short one. Geo's table holds the patterns alone, so their
/// widths are held to what it says of them.
const Set<String> _narrowUnits = {'degree', 'hour', 'minute'};

/// Holds the declared `unitPatterns`, `unitPatternWidths` and
/// `minimumGroupingDigits` to what the published formatters write, language
/// by language: each pattern is read off a measurement whose number every
/// language writes alike, and the grouping off the elevations 1531 and 15,310.
void _holdUnitPatterns(FixtureCase c) {
  final constants = c.fixture.constants ?? const <String, Object?>{};
  final declared = _object(constants['unitPatterns'], 'unitPatterns');
  final grouping = _object(
    constants['minimumGroupingDigits'],
    'minimumGroupingDigits',
  );
  expect(
    grouping.keys.toSet(),
    declared.keys.toSet(),
    reason: 'minimumGroupingDigits names the languages unitPatterns does',
  );
  for (final MapEntry(key: language, value: row) in declared.entries) {
    final written = _writtenPatterns(language);
    expectAgrees(
      written,
      row,
      reason: 'the declared unitPatterns of `$language`',
    );
    expectAgrees(
      _groupingDigits(language, written['meter'] ?? ''),
      grouping[language],
      reason: 'the declared minimumGroupingDigits of `$language`',
    );
  }
  final units = {
    for (final row in declared.values) ..._object(row, 'a language').keys,
  };
  expectAgrees(
    {
      for (final unit in units)
        unit: _narrowUnits.contains(unit) ? 'narrow' : 'short',
    },
    constants['unitPatternWidths'],
    reason: 'the declared unitPatternWidths',
  );
}

/// The pattern each unit is written in for a reader of [language], by its
/// ECMA-402 unit id, read off what the published formatters write: a
/// measurement of 5 of the unit, a duration of 2 hours and one of 5 minutes,
/// and a pace of 5 minutes, each number written in place of `{0}`.
Map<String, String> _writtenPatterns(String language) {
  UnitPreferences units({
    UnitLength length = UnitLength.metric,
    UnitPace pace = UnitPace.perTime,
    UnitSlope slope = UnitSlope.degrees,
    UnitTemperature temperature = UnitTemperature.celsius,
  }) => UnitPreferences(
    language: language,
    length: length,
    pace: pace,
    slope: slope,
    temperature: temperature,
  );
  String pattern(String written, String number) {
    final at = written.indexOf(number);
    if (at < 0 || written.indexOf(number, at + 1) >= 0) {
      fail('`$written` does not hold `$number` once, in `$language`');
    }
    return written.replaceFirst(number, '{0}');
  }

  const imperial = UnitLength.imperial;
  final metersPerFoot = convertLength(1, LengthUnit.foot, LengthUnit.meter);
  final centimetersPerInch = convertLength(
    1,
    LengthUnit.inch,
    LengthUnit.centimeter,
  );
  final metersPerMile = convertLength(1, LengthUnit.mile, LengthUnit.meter);
  final kmhPerMph = convertSpeed(
    1,
    SpeedUnit.milePerHour,
    SpeedUnit.kilometerPerHour,
  );
  final fiveDegreesOfGrade = convertSlope(
    5,
    SlopeUnit.percentage,
    SlopeUnit.degrees,
  );
  return {
    'celsius': pattern(formatTemperature(5, units()), '5'),
    'centimeter': pattern(formatSnowfall(5, units()), '5'),
    'degree': pattern(formatSlope(5, units()), '5'),
    'fahrenheit': pattern(
      formatTemperature(
        convertTemperature(
          5,
          TemperatureUnit.fahrenheit,
          TemperatureUnit.celsius,
        ),
        units(temperature: UnitTemperature.fahrenheit),
      ),
      '5',
    ),
    'foot': pattern(
      formatElevation(5 * metersPerFoot, units(length: imperial)),
      '5',
    ),
    'hour': pattern(formatDuration(7200, units()), '2'),
    'inch': pattern(
      formatSnowfall(5 * centimetersPerInch, units(length: imperial)),
      '5',
    ),
    'kilometer': pattern(formatDistance(5000, units()), '5'),
    'kilometer-per-hour': pattern(formatSpeed(5, units()), '5'),
    'meter': pattern(formatElevation(5, units()), '5'),
    'mile': pattern(
      formatDistance(5 * metersPerMile, units(length: imperial)),
      '5',
    ),
    'mile-per-hour': pattern(
      formatSpeed(5 * kmhPerMph, units(length: imperial)),
      '5',
    ),
    'minute': pattern(formatDuration(300, units()), '5'),
    'minute-per-kilometer': pattern(
      formatSpeed(12, units(pace: UnitPace.perDistance)),
      '5:00',
    ),
    'minute-per-mile': pattern(
      formatSpeed(
        12 * kmhPerMph,
        units(length: imperial, pace: UnitPace.perDistance),
      ),
      '5:00',
    ),
    'percent': pattern(
      formatSlope(fiveDegreesOfGrade, units(slope: UnitSlope.percentage)),
      '5',
    ),
  };
}

/// The fewest digits the first group of a number [language] groups holds, as
/// the elevations it writes in its [meter] pattern show: 1 where it groups
/// 1531, 2 where it groups 15,310 and not 1531.
int _groupingDigits(String language, String meter) {
  final units = UnitPreferences(language: language);
  bool grouped(double meters) =>
      formatElevation(meters, units) !=
      meter.replaceAll('{0}', meters.toStringAsFixed(0));
  if (grouped(1531)) return 1;
  if (grouped(15310)) return 2;
  fail('`$language` groups neither 1531 nor 15,310');
}

/// The rounding the formatters apply, named as the contract names it: a half
/// rounded away from zero both ways, on the decimal value a reader writes, so
/// 2.5° is `3°`, -2.5° is `-3°` and 850 m is `0.9 km`, though 0.85 is held in
/// binary as a little less.
String _roundingMode() {
  const english = UnitPreferences(language: 'en');
  final halves = [
    formatSlope(2.5, english),
    formatSlope(-2.5, english),
    formatDistance(850, english),
  ];
  return agrees(halves, const ['3°', '-3°', '0.9 km'])
      ? 'half-away-from-zero'
      : 'none the contract names: $halves';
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

Map<String, Object?> _seriesJson(ElevationSeries series) => {
  'hasElevation': series.hasElevation,
  'maxElevation': series.maxElevation,
  'minElevation': series.minElevation,
  'points': [
    for (final point in series.points)
      {
        'distance': point.distance,
        'elevation': point.elevation,
        'index': point.index,
        'lngLat': point.lngLat,
      },
  ],
  'totalDistance': series.totalDistance,
};

Map<String, Object?> _totalsJson(ProfileTotals totals) => {
  'ascent': totals.ascent,
  'descent': totals.descent,
  'distance': totals.distance,
  'elevationMax': totals.elevationMax,
  'elevationMin': totals.elevationMin,
  'gradeMax': totals.gradeMax,
};

GeoJsonGeometry? _geometry(Object? json) =>
    json == null ? null : GeoJsonGeometry.fromJson(json);

ProfileRange? _window(Object? json) {
  if (json == null) return null;
  final window = _object(json, 'window');
  return ProfileRange(
    from: _number(window['from'], 'from'),
    to: _number(window['to'], 'to'),
  );
}

ElevationDomain _domain(Object? json) {
  final domain = _object(json, 'domain');
  return ElevationDomain(
    min: _number(domain['min'], 'min'),
    max: _number(domain['max'], 'max'),
  );
}

UnitPreferences _units(Object? json) {
  final units = _object(json, 'units');
  return UnitPreferences(
    language: _text(units['language'], 'language'),
    length: UnitLength(_text(units['length'], 'length')),
    pace: UnitPace(_text(units['pace'], 'pace')),
    slope: UnitSlope(_text(units['slope'], 'slope')),
    temperature: UnitTemperature(_text(units['temperature'], 'temperature')),
  );
}

/// The segment [fields] writes, decoded as the REST API's `ItinerarySegment`
/// with the members the fixture writes and a placeholder for every other the
/// type requires, which no profile rule reads: an id of `segment`, position 0,
/// the `linestring` mode, revision 1, created at the epoch by `user`.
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

/// The waypoint [fields] writes, decoded as the REST API's
/// `ItineraryWaypoint` with the members the fixture writes and a placeholder
/// for every other the type requires, which no profile rule reads.
rest_schema.ItineraryWaypoint _restWaypoint(Map<String, Object?> fields) =>
    rest_schema.ItineraryWaypoint.fromJson({
      'amenities': const <Object?>[],
      'created_at': '1970-01-01T00:00:00Z',
      'created_by': {'id': 'user'},
      'id': 'waypoint',
      'itinerary_id': 'itinerary',
      'mode': 'point',
      'position': 0,
      'revision': 1,
      ...fields,
    });

/// [instant] as an RFC 3339 timestamp in UTC, its fraction of a second written
/// only where it has one, as the fixtures write an instant.
String _instant(DateTime instant) {
  final written = instant.toUtc().toIso8601String();
  return written.endsWith('.000Z')
      ? '${written.substring(0, written.length - 5)}Z'
      : written;
}

void main() {
  conformance('geo.profile.elevation-series', (c) {
    _hold(c, {'maxPoints': maxProfilePoints});
    // A line that climbs a meter a vertex from zero, so an elevation names the
    // vertex it was read at: one vertex over the ceiling comes back at exactly
    // the ceiling, both its ends kept.
    final over = buildElevationSeries(
      GeoJsonLineString([
        for (var i = 0; i <= maxProfilePoints; i++)
          [i / 1000, 45, i.toDouble()],
      ]),
    ).points;
    expect(over.length, maxProfilePoints);
    expect([over.first.elevation, over.last.elevation], [0, maxProfilePoints]);

    final input = c.inputMap;
    final geometry = _geometry(input['geometry']);
    final maxPoints = _wholeOrNull(input['maxPoints'], 'maxPoints');
    final series = maxPoints == null
        ? buildElevationSeries(geometry)
        : buildElevationSeries(geometry, maxPoints: maxPoints);
    expectAgrees(_seriesJson(series), c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.profile.totals', (c) {
    _hold(c, {
      'elevationNoiseThresholdMeters': elevationNoiseThresholdMeters,
      'gradeWindowMeters': gradeWindowMeters,
      'maxProfilePoints': maxProfilePoints,
    });
    final totals = profileTotals(_series(c.inputMap['series']));
    expectAgrees(_totalsJson(totals), c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.profile.slope-ramp', (c) {
    List<Map<String, Object?>> stops(List<SlopeRampStop> ramp) => [
      for (final stop in ramp) {'color': stop.color, 'degrees': stop.degrees},
    ];
    _hold(c, {
      'ascentRampStops': stops(ascentSlopeRamp),
      'descentRampStops': stops(descentSlopeRamp),
      'steepnessOverlaySlug': steepnessOverlaySlug,
      'steepnessThresholds': [
        for (final steepness in SteepnessClass.values) steepness.fromDegrees,
      ],
    });
    final degrees = _number(c.inputMap['degrees'], 'degrees');
    expectAgrees({
      'color': slopeRampColor(degrees),
      'steepness': classifySteepness(degrees)?.id,
    }, c.expect);
  });

  conformance('geo.profile.unit-formatting', (c) {
    final constants = c.fixture.constants ?? const <String, Object?>{};
    final unread = constants.keys.toSet().difference(const {
      'centimetersPerInch',
      'kilometersPerMile',
      'metersPerFoot',
      'metersPerMile',
      'minimumGroupingDigits',
      'roundingMode',
      'unitLengths',
      'unitPaces',
      'unitPatternWidths',
      'unitPatterns',
      'unitSlopes',
      'unitTemperatures',
    });
    if (unread.isNotEmpty) fail('the runner reads no constant $unread');
    _hold(c, {
      'centimetersPerInch': convertLength(
        1,
        LengthUnit.inch,
        LengthUnit.centimeter,
      ),
      'kilometersPerMile': convertLength(
        1,
        LengthUnit.mile,
        LengthUnit.kilometer,
      ),
      'metersPerFoot': convertLength(1, LengthUnit.foot, LengthUnit.meter),
      'metersPerMile': convertLength(1, LengthUnit.mile, LengthUnit.meter),
      'roundingMode': _roundingMode(),
      'unitLengths': [UnitLength.metric, UnitLength.imperial],
      'unitPaces': [UnitPace.perTime, UnitPace.perDistance],
      'unitSlopes': [UnitSlope.degrees, UnitSlope.percentage],
      'unitTemperatures': [UnitTemperature.celsius, UnitTemperature.fahrenheit],
    });
    _holdUnitPatterns(c);
    final input = c.inputMap;
    final units = _units(input['units']);
    final value = _numberOrNull(input['value'], 'value');
    final text = switch (_text(input['measure'], 'measure')) {
      'distance' => formatDistance(value, units),
      'elevation' => formatElevation(value, units),
      'slope' => formatSlope(value, units),
      'speed' => formatSpeed(value, units),
      'temperature' => formatTemperature(value, units),
      'duration' => formatDuration(value, units),
      'humidity' => formatHumidity(value, units),
      'snowfall' => formatSnowfall(value, units),
      final measure => fail('`$measure` is no measure'),
    };
    expectAgrees(text, c.expect);
  });

  conformance('geo.profile.split-duration', (c) {
    _hold(c, {
      'minutesPerHour': convertDuration(
        1,
        DurationUnit.hour,
        DurationUnit.minute,
      ),
      'secondsPerMinute': convertDuration(
        1,
        DurationUnit.minute,
        DurationUnit.second,
      ),
    });
    final split = splitDuration(
      _numberOrNull(c.inputMap['seconds'], 'seconds'),
    );
    expectAgrees(
      split == null ? null : {'hours': split.hours, 'minutes': split.minutes},
      c.expect,
    );
  });

  conformance('geo.profile.climbs', (c) {
    _hold(c, {
      'closeGradePercent': climbCloseGradePercent,
      'closeWindowKm': climbCloseWindowKm,
      'minClimbLengthKm': minClimbLengthKm,
      'minGradePercent': minClimbGradePercent,
      'openGradePercent': climbOpenGradePercent,
      'openWindowKm': climbOpenWindowKm,
      'scoreThresholds': {
        for (final category in ClimbCategory.values)
          category.id: category.minimumScore,
      },
    });
    final input = c.inputMap;
    if (input['points'] == null) {
      final category = climbCategoryFor(
        _number(input['lengthMeters'], 'lengthMeters'),
        _number(input['avgGradePercent'], 'avgGradePercent'),
      );
      expectAgrees(category?.id, c.expect);
      return;
    }
    final points = [
      for (final item in _list(input['points'], 'points'))
        RouteProfilePoint(
          distanceKm: _number(
            _object(item, 'a point')['distanceKm'],
            'distanceKm',
          ),
          elevation: _number(
            _object(item, 'a point')['elevation'],
            'elevation',
          ),
        ),
    ];
    expectAgrees(
      [
        for (final climb in detectClimbs(points))
          {
            'avgGradePercent': climb.avgGradePercent,
            'category': climb.category.id,
            'endKm': climb.endKm,
            'peakElevation': climb.peakElevation,
            'startKm': climb.startKm,
          },
      ],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.range-totals', (c) {
    _hold(c, {
      'elevationNoiseThresholdMeters': elevationNoiseThresholdMeters,
      'gradeWindowMeters': gradeWindowMeters,
    });
    final input = c.inputMap;
    final range = _object(input['range'], 'range');
    final totals = rangeTotals(
      _series(input['series']),
      _number(range['from'], 'from'),
      _number(range['to'], 'to'),
    );
    expectAgrees(_totalsJson(totals), c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.profile.info-bands', (c) {
    // Each segment is the REST API's along the case's `geojson`, and its
    // entries are the ones the case lists for it, read off it by identity.
    final segments = <rest_schema.ItinerarySegment>[];
    final entries =
        Map<rest_schema.ItinerarySegment, List<InfoRange<Object>>>.identity();
    for (final item in _list(c.inputMap['segments'], 'segments')) {
      final written = _object(item, 'a segment');
      final segment = _segment({'geojson': written['geojson']});
      segments.add(segment);
      entries[segment] = [
        for (final entry in _list(written['info'], 'info'))
          InfoRange<Object>(
            fromIndex: _whole(
              _object(entry, 'an entry')['from_index'],
              'from_index',
            ),
            toIndex: _whole(_object(entry, 'an entry')['to_index'], 'to_index'),
            value: _infoValue(_object(entry, 'an entry')['value']),
          ),
      ];
    }
    final bands = buildInfoBands(
      segments,
      ranges: (segment) => entries[segment],
    );
    expectAgrees(
      [
        for (final band in bands)
          {'endKm': band.endKm, 'startKm': band.startKm, 'value': band.value},
      ],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
    // The agreement reads 0 and -0 as one number, so each band's value is
    // held again as Geo compares one: the sign of a zero is part of it.
    final expected = _list(c.expect, 'the bands');
    for (final (index, band) in bands.indexed) {
      final value = _infoValue(_object(expected[index], 'a band')['value']);
      if (!_sameValue(band.value, value)) {
        fail('band $index holds ${band.value}, where the case states $value');
      }
    }
  });

  conformance('geo.profile.characteristics', (c) {
    final ranks = _object(
      c.fixture.constants?['trailDifficultyRank'],
      'trailDifficultyRank',
    );
    for (final MapEntry(:key, :value) in ranks.entries) {
      expectAgrees(
        trailDifficultyRank(rest_schema.TrailDifficultyType(key)),
        value,
        reason: 'the rank of $key',
      );
    }
    final input = c.inputMap;
    final segments = [
      for (final item in _list(input['segments'], 'segments'))
        _segment(_object(item, 'a segment')),
    ];
    final waypoints = [
      for (final item in _list(input['waypoints'], 'waypoints'))
        _restWaypoint(_object(item, 'a waypoint')),
    ];
    final summary = profileCharacteristics(segments, waypoints: waypoints);
    expectAgrees({
      'altitudeMax': summary.altitudeMax,
      'altitudeMin': summary.altitudeMin,
      'ascent': summary.ascent,
      'descent': summary.descent,
      'distance': summary.distance,
      'duration': summary.duration,
      'durationPartial': summary.durationPartial,
      'slopeMax': summary.slopeMax,
      'slopeMin': summary.slopeMin,
      'stopDuration': summary.stopDuration,
      'trailDifficultyMax': summary.trailDifficultyMax,
      'trailDifficultyMin': summary.trailDifficultyMin,
    }, c.expect);
  });

  conformance('geo.profile.committed-pace', (c) {
    final segments = [
      for (final item in _list(c.inputMap['segments'], 'segments'))
        _segment(_object(item, 'a segment')),
    ];
    expectAgrees(
      committedPace(segments),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.pace-clock', (c) {
    final input = c.inputMap;
    final Object? answer = switch (_text(input['operation'], 'operation')) {
      'format' => formatPaceClock(_numberOrNull(input['minutes'], 'minutes')),
      'parse' => parsePaceClock(_text(input['text'], 'text')),
      'toClockNumber' => paceMinutesToClockNumber(
        _numberOrNull(input['minutes'], 'minutes'),
      ),
      'fromClockNumber' => paceClockNumberToMinutes(
        _numberOrNull(input['value'], 'value'),
      ),
      final operation => fail('`$operation` is no operation of the pace clock'),
    };
    expectAgrees(answer, c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.profile.distance-ticks', (c) {
    _hold(c, {'defaultTarget': defaultDistanceTickCount});
    final input = c.inputMap;
    final range = _object(input['range'], 'range');
    final from = _number(range['from'], 'from');
    final to = _number(range['to'], 'to');
    final length = UnitLength(_text(input['length'], 'length'));
    final target = _wholeOrNull(input['target'], 'target');
    final ticks = target == null
        ? distanceTicks(from, to, length)
        : distanceTicks(from, to, length, target: target);
    expectAgrees(
      [
        for (final tick in ticks)
          {
            'fractionDigits': tick.fractionDigits,
            'meters': tick.meters,
            'value': tick.value,
          },
      ],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.plot-scale', (c) {
    _hold(c, {
      'baseline': profileBaseline,
      'bottomInset': profileBottomInset,
      'topInset': profileTopInset,
      'viewBox': profileViewBox,
    });
    final input = c.inputMap;
    final x = profileX(
      _number(input['distance'], 'distance'),
      _number(input['totalDistance'], 'totalDistance'),
      _window(input['window']),
    );
    final y = profileY(
      _number(input['elevation'], 'elevation'),
      _domain(input['domain']),
    );
    expectAgrees({'x': x, 'y': y}, c.expect, tolerance: c.fixture.tolerance);
  });

  conformance('geo.profile.domain', (c) {
    _hold(c, {
      'emptyDomain': {
        'max': emptyElevationDomain.max,
        'min': emptyElevationDomain.min,
      },
      'minSpanMeters': minDomainSpanMeters,
      'roundingSteps': [
        for (final step in domainRoundingSteps)
          {
            'stepMeters': step.stepMeters,
            'uptoSpanMeters': step.uptoSpanMeters,
          },
      ],
    });
    final input = c.inputMap;
    final name =
        _textOrNull(input['anchor'], 'anchor') ?? ProfileAnchor.route.id;
    final anchor = ProfileAnchor.values.firstWhere(
      (anchor) => anchor.id == name,
      orElse: () => fail('`$name` is no anchor'),
    );
    final domain = anchoredDomain(
      _series(input['series']),
      anchor,
      _window(input['window']),
    );
    expectAgrees({
      'max': domain.max,
      'min': domain.min,
      'ticks': domainTicks(domain),
    }, c.expect);
  });

  conformance('geo.profile.chart-path', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final series = _series(input['series']);
    final domain = _domain(input['domain']);
    final window = _window(input['window']);
    final line = [
      for (final point in profilePolyline(series, domain, window))
        [point.x, point.y],
    ];
    final area = [
      for (final command in profileAreaPath(series, domain, window))
        switch (command) {
          PlotMove(:final point) => ['M', point.x, point.y],
          PlotLine(:final point) => ['L', point.x, point.y],
          PlotClose() => ['Z'],
          _ => fail('a command this runner does not know: $command'),
        },
    ];
    expectAgrees(
      {'area': area, 'line': line},
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.curve-stops', (c) {
    final input = c.inputMap;
    final stretches = [
      for (final item in _list(input['stretches'], 'stretches'))
        CurveColor(
          from: _number(_object(item, 'a stretch')['from'], 'from'),
          to: _number(_object(item, 'a stretch')['to'], 'to'),
          color: _text(_object(item, 'a stretch')['color'], 'color'),
        ),
    ];
    final stops = curveStops(
      stretches,
      _number(input['totalDistance'], 'totalDistance'),
      _window(input['window']),
    );
    expectAgrees(
      [
        for (final stop in stops) {'color': stop.color, 'offset': stop.offset},
      ],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.stretch-at', (c) {
    final input = c.inputMap;
    final stretches = [
      for (final item in _list(input['stretches'], 'stretches'))
        ProfileClass(
          from: _number(_object(item, 'a stretch')['from'], 'from'),
          to: _number(_object(item, 'a stretch')['to'], 'to'),
          color: '',
          label: _text(_object(item, 'a stretch')['name'], 'name'),
        ),
    ];
    final stretch = stretchAt(
      stretches,
      _number(input['distance'], 'distance'),
    );
    expectAgrees(stretch?.label, c.expect);
  });

  conformance('geo.profile.slope-stretches', (c) {
    _hold(c, {
      'buckets': [
        for (final bucket in slopeBuckets)
          {'color': bucket.color, 'from': bucket.from, 'key': bucket.key},
      ],
      'gradeWindowMeters': gradeWindowMeters,
    });
    final series = _series(c.inputMap['series']);
    expectAgrees([
      for (final stretch in slopeStretches(series.points))
        {
          'color': stretch.color,
          'from': stretch.from,
          'key': stretch.label,
          'to': stretch.to,
        },
    ], c.expect);
  });

  conformance('geo.profile.grade-at', (c) {
    _hold(c, {'gradeWindowMeters': gradeWindowMeters});
    final input = c.inputMap;
    expectAgrees(
      gradeAt(
        _series(input['series']).points,
        _number(input['distance'], 'distance'),
      ),
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.scrub-grid', (c) {
    _hold(c, {'columns': profileScrubColumns});
    final input = c.inputMap;
    final window =
        _window(input['window']) ?? fail('the case states no `window`');
    final grid = scrubGrid(_series(input['series']).points, window);
    final runs = <(int, int, int?)>[];
    for (var column = 0; column < grid.length; column++) {
      final sample = grid[column];
      if (runs.isNotEmpty && runs.last.$3 == sample) {
        runs[runs.length - 1] = (runs.last.$1, column, sample);
      } else {
        runs.add((column, column, sample));
      }
    }
    expectAgrees(
      {
        'centres': [
          for (final column in _list(input['centres'], 'centres'))
            scrubDistance(_whole(column, 'a column'), window),
        ],
        'runs': [
          for (final (first, last, sample) in runs)
            {'first': first, 'last': last, 'sample': sample},
        ],
      },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.window-clamp', (c) {
    _hold(c, {'minSpanMeters': minRangeSpanMeters});
    final input = c.inputMap;
    final window =
        _window(input['window']) ?? fail('the case states no `window`');
    final drawn = clampRange(
      window,
      _number(input['totalDistance'], 'totalDistance'),
    );
    expectAgrees({'from': drawn.from, 'to': drawn.to}, c.expect);
  });

  conformance('geo.profile.curve-placement', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final places = [
      for (final item in _list(input['waypoints'], 'waypoints'))
        _place(_object(item, 'a waypoint')),
    ];
    final window =
        _window(input['window']) ?? fail('the case states no `window`');
    final placement = placeOnCurve(
      _series(input['series']),
      null,
      _domain(input['domain']),
      window,
      places,
    );
    expectAgrees(
      {
        'cutoffs': [
          for (final cutoff in placement.cutoffs)
            {
              'cutoffAt': _instant(cutoff.cutoffAt),
              'key': cutoff.key,
              'x': cutoff.x,
            },
        ],
        'dividers': [
          for (final divider in placement.dividers)
            {
              'key': divider.key,
              'name': divider.name,
              'x': divider.x,
              'y': divider.y,
            },
        ],
        'pins': [
          for (final pin in placement.pins)
            {'altitude': pin.altitude, 'key': pin.key, 'x': pin.x, 'y': pin.y},
        ],
      },
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.axis-label-culling', (c) {
    _hold(c, {'gutterPixels': axisLabelGutter});
    final boxes = [
      for (final item in _list(c.inputMap['boxes'], 'boxes'))
        AxisLabelBox(
          key: _text(_object(item, 'a box')['key'], 'key'),
          left: _number(_object(item, 'a box')['left'], 'left'),
          right: _number(_object(item, 'a box')['right'], 'right'),
        ),
    ];
    expectAgrees(cullCrowdedLabels(boxes), c.expect);
  });

  conformance('geo.profile.window-spans', (c) {
    final input = c.inputMap;
    final spans = [
      for (final item in _list(input['spans'], 'spans'))
        ProfileRange(
          from: _number(_object(item, 'a span')['from'], 'from'),
          to: _number(_object(item, 'a span')['to'], 'to'),
        ),
    ];
    final placed = placeSpans(
      spans,
      _number(input['totalDistance'], 'totalDistance'),
      _window(input['window']),
    );
    expectAgrees(
      [
        for (final span in placed)
          {
            'end': span.end,
            'from': span.from,
            'index': span.index,
            'start': span.start,
            'to': span.to,
          },
      ],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });

  conformance('geo.profile.resolve-waypoints', (c) {
    _hold(c, {
      'belongingMeters': waypointBelongingMeters,
      'proximityMeters': waypointProximityMeters,
    });
    final input = c.inputMap;
    final waypoints = <ProfileWaypoint>[
      for (final item in _list(input['waypoints'], 'waypoints'))
        _waypoint(_object(item, 'a waypoint')),
    ];
    expectAgrees(
      [
        for (final placed in resolveWaypoints(
          _geometry(input['geometry']),
          waypoints,
        ))
          {
            'distance': placed.distance,
            'id': placed.waypoint.id,
            'key': placed.key,
          },
      ],
      c.expect,
      tolerance: c.fixture.tolerance,
    );
  });
}

ProfileWaypoint _waypoint(Map<String, Object?> waypoint) {
  final id = _text(waypoint['id'], 'id');
  if (waypoint['lngLat'] case final lngLat?) {
    return ProfileWaypointAtPosition(
      id: id,
      position: [
        for (final value in _list(lngLat, 'lngLat')) _number(value, 'lngLat'),
      ],
    );
  }
  return ProfileWaypointAtDistance(
    id: id,
    distance: _number(waypoint['distance'], 'distance'),
  );
}

ProfilePlace _place(Map<String, Object?> waypoint) {
  final cutoffAt = _textOrNull(waypoint['cutoffAt'], 'cutoffAt');
  return ProfilePlace(
    placement: ProfileWaypointAtDistance(
      id: _text(waypoint['id'], 'id'),
      distance: _number(waypoint['distance'], 'distance'),
    ),
    name: _textOrNull(waypoint['name'], 'name'),
    divides: _flagOrNull(waypoint['divides'], 'divides'),
    isPinned: _flagOrNull(waypoint['pin'], 'pin') ?? true,
    details: cutoffAt == null
        ? null
        : WaypointDetails(
            timing: WaypointDetailsTiming(cutoffAt: DateTime.parse(cutoffAt)),
          ),
  );
}
