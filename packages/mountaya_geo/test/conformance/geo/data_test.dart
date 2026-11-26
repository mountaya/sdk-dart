/// The itinerary's data as an element reads it: its segments collapsed into
/// legs, its waypoints into places, its restricted stretches, and the engines
/// that read an itinerary by its id and share the answers.
library;

import 'dart:async';

import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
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

String _text(Object? json, String what) => switch (json) {
  final String value => value,
  _ => fail('`$what` is not text: $json'),
};

int _whole(Object? json, String what) => switch (json) {
  final int value => value,
  final double value when value == value.roundToDouble() => value.toInt(),
  _ => fail('`$what` is not a whole number: $json'),
};

/// The creation instant every record a fixture does not date is given; no
/// rule reads it.
const String _epoch = '1970-01-01T00:00:00.000Z';

/// [json] where it is text, else `null`.
String? _textOrNull(Object? json) => json is String ? json : null;

/// [json] where it is text the wire's `format: uri` type holds, which is any
/// text, else `null`: the wire's own reader is asked, as no other rule reads an
/// address as the decoder does.
String? _webAddressOrNull(Object? json) {
  if (json is! String) return null;
  try {
    rest_schema.WaypointPhoto.fromJson({'url': json});
    return json;
  } on FormatException {
    return null;
  }
}

/// The segment [fields] writes, decoded as the REST API's `ItinerarySegment`
/// with the members the fixture writes and a placeholder for every other the
/// type requires, which no rule reads: an id of `segment`, position 0, the
/// `linestring` mode, revision 1, created at the epoch by `user`.
///
/// A creator the fixture writes as an id is the user it names.
rest_schema.ItinerarySegment _segment(Map<String, Object?> fields) {
  final id = _textOrNull(fields['id']) ?? 'segment';
  return rest_schema.ItinerarySegment.fromJson({
    'created_at': _epoch,
    'id': id,
    'itinerary_id': 'itinerary',
    'mode': 'linestring',
    'name': id,
    'position': 0,
    'revision': 1,
    ...fields,
    'created_by': {'id': _textOrNull(fields['created_by']) ?? 'user'},
  });
}

/// The segment group [fields] writes, decoded as the REST API's, its creator
/// written as the id of the user it names.
rest_schema.ItinerarySegmentGroup _group(Map<String, Object?> fields) =>
    rest_schema.ItinerarySegmentGroup.fromJson({
      ...fields,
      'created_by': {'id': _text(fields['created_by'], 'created_by')},
    });

/// [instant] as an RFC 3339 timestamp in UTC, its fraction of a second
/// written only where it has one, as the fixtures write an instant.
String _instant(DateTime instant) {
  final written = instant.toUtc().toIso8601String();
  return written.endsWith('.000Z')
      ? '${written.substring(0, written.length - 5)}Z'
      : written;
}

/// An object of the members of [members] that hold something, each under its
/// key.
Map<String, Object?> _present(Map<String, Object?> members) => {
  for (final MapEntry(:key, :value) in members.entries) key: ?value,
};

void main() {
  conformance('geo.data.segment-groups', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final written = [
      for (final item in _list(input['segments'], 'segments'))
        _object(item, 'a segment'),
    ];
    final segments = [for (final fields in written) _segment(fields)];
    final groups = [
      for (final item in _list(input['groups'], 'groups'))
        _group(_object(item, 'a group')),
    ];
    final projected = applySegmentGroups(segments, groups);
    // A segment that passes as itself is the same instance, and is written
    // with the members its case wrote; a collapsed one with every member of
    // the wire's segment. The fixture writes a creator as its id.
    expectAgrees([
      for (final segment in projected)
        () {
          final wire = segment.toJson()..['created_by'] = segment.created_by.id;
          final passed = segments.indexWhere(
            (held) => identical(held, segment),
          );
          final keys = passed < 0 ? wire.keys : written[passed].keys;
          return {for (final key in keys) key: wire[key]};
        }(),
    ], c.expect);
  });

  conformance('geo.data.road-access-kinds', (c) {
    final constants = c.fixture.constants ?? const <String, Object?>{};
    expectAgrees(
      [for (final kind in RoadAccessKind.values) kind.id],
      constants['kinds'],
      reason: 'the declared `kinds`',
    );
    expectAgrees(
      {
        for (final MapEntry(:key, :value) in roadAccessValueKinds.entries)
          key: value?.id,
      },
      constants['valueKinds'],
      reason: 'the declared `valueKinds`',
    );
    expectAgrees(
      roadAccessKindOf(const [
        rest_schema.RoadAccessRestrictionType('a-value-no-table-names'),
      ])?.id,
      constants['unknownValueKind'],
      reason: 'the declared `unknownValueKind`',
    );
    final values = [
      for (final value in _list(c.inputMap['values'], 'values'))
        _text(value, 'a value'),
    ];
    final kind = roadAccessKindOf([
      for (final value in values) rest_schema.RoadAccessRestrictionType(value),
    ]);
    // The Data API's values are read by the same rule, whatever surface wrote
    // the case's spelling.
    expect(
      roadAccessKindOfDataApi([
        for (final value in values)
          data_schema.RoadAccessRestrictionType(value),
      ]),
      kind,
    );
    expectAgrees(kind?.id, c.expect);
  });

  conformance('geo.data.road-access-stretches', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final geometry = switch (input['geometry']) {
      null => null,
      final json => GeoJsonGeometry.fromJson(json),
    };
    final info = switch (input['info']) {
      null => null,
      final json => [
        for (final item in _list(json, 'info'))
          rest_schema.RoadAccessInfo.fromJson(item),
      ],
    };
    expectAgrees([
      for (final feature in roadAccessFeatures(geometry, info))
        {
          'geometry': feature.geometry?.toJson(),
          'kind': feature.properties['kind'],
        },
    ], c.expect);
  });

  conformance('geo.data.itinerary-segments', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final input = c.inputMap;
    final legs = itinerarySegments(
      [
        for (final item in _list(input['segments'], 'segments'))
          _segment(_object(item, 'a segment')),
      ],
      [
        for (final item in _list(input['groups'], 'groups'))
          _group(_object(item, 'a group')),
      ],
    );
    // A leg states no running total and no difficulty, which the fixture
    // writes as null for every leg.
    expectAgrees([
      for (final leg in legs)
        {
          'geojson': leg.geometry?.toJson(),
          'id': leg.id,
          'metrics': {
            'altitudeMax': leg.altitudeMax,
            'altitudeMin': leg.altitudeMin,
            'ascent': null,
            'descent': null,
            'difficulty': null,
            'distance': null,
            'duration': leg.duration,
            'sectionAscent': leg.sectionAscent,
            'sectionDescent': leg.sectionDescent,
            'sectionDistance': leg.sectionDistance,
          },
          'name': leg.name,
          'color': ?leg.color,
          if (leg.memberIds.isNotEmpty) 'memberIds': leg.memberIds,
        },
    ], c.expect);
  });

  conformance('geo.data.itinerary-waypoints', (c) {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    final places = itineraryWaypoints([
      for (final item in _list(c.inputMap['waypoints'], 'waypoints'))
        rest_schema.ItineraryWaypoint.fromJson(
          _wireWaypoint(_object(item, 'a waypoint')),
        ),
    ]);
    expectAgrees([for (final place in places) _writtenPlace(place)], c.expect);
  });

  // `geo.data.itinerary-waypoints`: the runner hands the wire's decoder only what the wire's type
  // holds, so a cut-off the anchor refuses is left out, as both native runners leave it, and a
  // web address, which the wire's type keeps as the text it was sent in, is kept, one with no
  // scheme included.
  test('the waypoint a case writes keeps every address and leaves out a '
      "cut-off the wire's type does not hold", () {
    final waypoint = rest_schema.ItineraryWaypoint.fromJson(
      _wireWaypoint({
        'id': 'refuge',
        'position': 0,
        'geojson': {
          'type': 'Point',
          'coordinates': [6.86, 45.83],
        },
        'contact': {
          'website': 'refuge.example',
          'booking_url': '/book',
          'phone': '+33 4 50 00 00 00',
        },
        'media': {
          'photos': [
            {'url': 'www.refuge.example/a.jpg'},
            {'url': 'https://refuge.example/b.jpg', 'caption': 'North face'},
          ],
          'links': [
            {'label': 'Topo', 'url': 'topo.pdf'},
            {'label': 'Map', 'url': 'https://refuge.example/map'},
          ],
        },
        'timing': {'cutoff_at': '2026-07-01', 'stop_duration': 900},
      }),
    );

    expect(waypoint.contact?.website, 'refuge.example');
    expect(waypoint.contact?.booking_url, '/book');
    expect(waypoint.contact?.phone, '+33 4 50 00 00 00');
    expect(waypoint.media?.photos?.map((photo) => photo.url.text), [
      'www.refuge.example/a.jpg',
      'https://refuge.example/b.jpg',
    ]);
    expect(waypoint.media?.links?.map((link) => link.label), ['Topo', 'Map']);
    expect(waypoint.timing?.cutoff_at, isNull);
    expect(waypoint.timing?.stop_duration, 900);
    expect(
      rest_schema.ItineraryWaypoint.fromJson(
        _wireWaypoint({
          'id': 'refuge',
          'position': 0,
          'timing': {'cutoff_at': '2026-07-01T06:00:00Z'},
        }),
      ).timing?.cutoff_at,
      DateTime.utc(2026, 7, 1, 6),
    );
  });

  conformance('geo.data.itinerary-resource', (c) async {
    expect(c.fixture.constants, isNull, reason: 'the fixture declares none');
    // A case stating `answered` answers every read with its segment's members
    // and its waypoints, and reads the summary each snapshot shows.
    final answered = c.inputMap['answered'] as Map<String, Object?>?;
    final reads = _Reads(answered: answered);
    final engine = ItineraryResourceEngine(reads.cache('a'));
    final snapshots = <Object?>[];
    try {
      for (final item in _list(c.inputMap['steps'], 'steps')) {
        final step = _object(item, 'a step');
        switch (_text(step['step'], 'step')) {
          case 'configure':
            engine.configure(
              reads.cache(_text(step['source'], 'source')),
              _textOrNull(step['itinerary']),
              surface: _surface(step),
            );
          case 'answer':
            reads.answer(_whole(step['request'], 'request'));
          case 'fail':
            reads.failRead(_whole(step['request'], 'request'));
          case final other:
            fail('`$other` is no step');
        }
        await pumpEventQueue();
        snapshots.add({
          ..._shown(engine.state),
          if (answered != null)
            'characteristics': switch (engine.state) {
              ItineraryResourceResolved(:final itinerary) =>
                _writtenCharacteristics(itinerary.characteristics),
              _ => null,
            },
        });
      }
    } finally {
      engine.close();
      reads.drain();
      await pumpEventQueue();
    }
    expectAgrees({
      'requests': reads.requests,
      'snapshots': snapshots,
    }, c.expect);
  });

  conformance('geo.data.itinerary-cache', (c) async {
    expectAgrees(
      ItineraryResourceCache.capacity,
      c.fixture.constants?['capacity'],
      reason: 'the declared `capacity`',
    );
    final reads = _Reads();
    final watching = <String, ItineraryResourceEngine>{};
    try {
      for (final item in _list(c.inputMap['steps'], 'steps')) {
        final step = _object(item, 'a step');
        switch (_text(step['step'], 'step')) {
          case 'watch':
            final element = _text(step['element'], 'element');
            if (watching.containsKey(element)) {
              fail('the element `$element` watches twice');
            }
            watching[element] = ItineraryResourceEngine(
              reads.cache(_text(step['source'], 'source')),
              itineraryId: _textOrNull(step['itinerary']),
              surface: _surface(step),
            );
          case 'read':
            // An element that asks once and goes.
            ItineraryResourceEngine(
              reads.cache(_text(step['source'], 'source')),
              itineraryId: _textOrNull(step['itinerary']),
              surface: _surface(step),
            ).close();
          case 'answer':
            reads.answer(_whole(step['request'], 'request'));
          case 'fail':
            reads.failRead(_whole(step['request'], 'request'));
          case 'invalidate':
            reads
                .cache(_text(step['source'], 'source'))
                .invalidate(_textOrNull(step['itinerary']));
          case final other:
            fail('`$other` is no step');
        }
        await pumpEventQueue();
      }
      expectAgrees({
        'requests': reads.requests,
        'shows': {
          for (final MapEntry(:key, :value) in watching.entries)
            key: _shown(value.state),
        },
      }, c.expect);
    } finally {
      for (final engine in watching.values) {
        engine.close();
      }
      reads.drain();
      await pumpEventQueue();
    }
  });
}

/// The surface a step names, the draft being the one a question names no
/// surface for.
rest_schema.ReadSurface? _surface(Map<String, Object?> step) =>
    switch (_text(step['surface'], 'surface')) {
      'draft' => null,
      'published' => rest_schema.ReadSurface.published,
      final other => fail('`$other` is no surface'),
    };

/// What an element shows as the fixtures read it: `idle`, `resolving` or
/// `failed` with nothing shown, or `resolved` with the read whose answer it
/// shows, every projection of it held.
Map<String, Object?> _shown(ItineraryResource state) => switch (state) {
  ItineraryResourceIdle() => {'shows': null, 'state': 'idle'},
  ItineraryResourceResolving() => {'shows': null, 'state': 'resolving'},
  ItineraryResourceFailed() => {'shows': null, 'state': 'failed'},
  ItineraryResourceResolved(:final itinerary) => {
    'shows': _answeredRead(itinerary),
    'state': 'resolved',
  },
  _ => fail('a state this runner does not know: $state'),
};

/// The read [itinerary] answers: every answer of a script carries a geometry
/// and one leg named by its read.
int _answeredRead(ResolvedItinerary itinerary) {
  final legs = itinerary.legs;
  final read = legs.isEmpty || !legs.first.id.startsWith('read-')
      ? null
      : int.tryParse(legs.first.id.substring('read-'.length));
  if (itinerary.geometry == null || read == null) {
    fail('a resolved element shows no answer a read names');
  }
  return read;
}

/// What a read a step fails with.
final class _Failed implements Exception {
  const _Failed(this.read);

  final int read;

  @override
  String toString() => 'read $read failed';
}

/// Two clients, `a` and `b`, each a cache over a source that holds every
/// read it is sent open until a step settles it, the reads numbered from 0
/// in the order sent, across clients.
final class _Reads {
  /// Reads answered as [answered] says, where a case states it.
  _Reads({this.answered});

  /// What every read is answered with, where a case states it: `segment`, the
  /// members of the one segment, and `waypoints`, the itinerary's waypoints.
  final Map<String, Object?>? answered;

  final List<
    ({
      String itinerary,
      rest_schema.ReadSurface? surface,
      String client,
      Completer<rest_schema.ItineraryWithDetails> answer,
    })
  >
  _sent = [];
  final Set<int> _settled = {};
  final Map<String, ItineraryResourceCache> _caches = {};

  /// The cache of the client a step names, made the first time it is named.
  ItineraryResourceCache cache(String client) {
    if (client != 'a' && client != 'b') fail('`$client` is no client');
    return _caches.putIfAbsent(
      client,
      () => ItineraryResourceCache((itineraryId, surface) {
        final answer = Completer<rest_schema.ItineraryWithDetails>();
        _sent.add((
          itinerary: itineraryId,
          surface: surface,
          client: client,
          answer: answer,
        ));
        return answer.future;
      }),
    );
  }

  /// Answers the read [index] with an itinerary whose one segment names the
  /// read.
  void answer(int index) {
    final read = _open(index);
    read.answer.complete(
      rest_schema.ItineraryWithDetails.fromJson({
        'activity_id': 'hiking',
        'ascent': null,
        'count': {'groups': 0, 'segments': 1, 'waypoints': 0},
        'created_at': _epoch,
        'created_by': {'id': 'user'},
        'description': null,
        'distance': 1000,
        'etag': 'etag',
        'groups': const <Object?>[],
        'has_unpublished_changes': false,
        'id': read.itinerary,
        'is_private': false,
        'is_verified': false,
        'name': read.itinerary,
        'organization_id': null,
        'published_at': null,
        'revision': 1,
        'segments': [
          _segment({
            'geojson': {
              'coordinates': [
                [6.0, 45.0],
                [6.01, 45.0],
              ],
              'type': 'LineString',
            },
            'id': 'read-$index',
            'position': 0,
            ...?answered?['segment'] as Map<String, Object?>?,
          }).toJson(),
        ],
        'status': 'draft',
        'updated_at': _epoch,
        'waypoints': [
          for (final (position, item)
              in ((answered?['waypoints'] as List<Object?>?) ?? const [])
                  .indexed)
            _wireWaypoint({
              ...item as Map<String, Object?>,
              'id': 'waypoint-$position',
              'position': position,
              'geojson': {
                'coordinates': [6.0, 45.0],
                'type': 'Point',
              },
            }),
        ],
      }),
    );
  }

  /// Fails the read [index].
  void failRead(int index) => _open(index).answer.completeError(_Failed(index));

  /// Fails every read still open, so nothing waits once a case ends.
  void drain() {
    for (var index = 0; index < _sent.length; index++) {
      if (_settled.add(index)) {
        _sent[index].answer.completeError(_Failed(index));
      }
    }
  }

  /// Every read sent, with its `itinerary`, `source` and `surface`.
  List<Object?> get requests => [
    for (final read in _sent)
      {
        'itinerary': read.itinerary,
        'source': read.client,
        'surface': read.surface?.value ?? 'draft',
      },
  ];

  /// The read [index], which must have been sent and not yet settled.
  ({
    String itinerary,
    rest_schema.ReadSurface? surface,
    String client,
    Completer<rest_schema.ItineraryWithDetails> answer,
  })
  _open(int index) {
    if (index < 0 || index >= _sent.length) {
      fail('read $index was never sent');
    }
    if (!_settled.add(index)) fail('read $index is settled twice');
    return _sent[index];
  }
}

/// The waypoint [fields] writes, as the REST API answers one: each member read
/// in the shape the wire's type holds and left out in any other, a list's
/// entries one by one, as no decoder of the wire's hands a waypoint over
/// holding a colour of 7, an icon that is an object, an address that is a list,
/// a cut-off the anchor refuses or a stop of no whole number of seconds
/// (`CONTRACT-GAPS.md`), and a placeholder for every member the type requires
/// that no rule reads.
///
/// An address is held as the wire's decoder holds it, which keeps any text, one
/// with no scheme included.
Map<String, Object?> _wireWaypoint(Map<String, Object?> fields) => {
  'amenities': [
    for (final entry in switch (fields['amenities']) {
      final List<Object?> list => list,
      _ => const <Object?>[],
    })
      ?_textOrNull(entry),
  ],
  'color': _textOrNull(fields['color']),
  'contact': switch (fields['contact']) {
    final Map<String, Object?> contact => {
      for (final key in const ['address', 'email', 'opening_hours', 'phone'])
        key: _textOrNull(contact[key]),
      for (final key in const ['booking_url', 'website'])
        key: _webAddressOrNull(contact[key]),
    },
    _ => null,
  },
  'created_at': _epoch,
  'created_by': {'id': 'user'},
  'description': _textOrNull(fields['description']),
  'geojson': fields['geojson'],
  'icon': _textOrNull(fields['icon']),
  'id': _text(fields['id'], 'id'),
  'itinerary_id': 'itinerary',
  'media': switch (fields['media']) {
    final Map<String, Object?> media => {
      'links': switch (media['links']) {
        final List<Object?> links => [
          for (final link in links)
            if (link case {
              'label': final String label,
              'url': final String url,
            } when _webAddressOrNull(url) != null)
              {'label': label, 'url': url},
        ],
        _ => null,
      },
      'photos': switch (media['photos']) {
        final List<Object?> photos => [
          for (final photo in photos)
            if (photo case final Map<String, Object?> entry)
              if (_webAddressOrNull(entry['url']) case final url?)
                {'url': url, 'caption': ?_textOrNull(entry['caption'])},
        ],
        _ => null,
      },
    },
    _ => null,
  },
  'mode': 'point',
  'name': _textOrNull(fields['name']),
  'position': _whole(fields['position'], 'position'),
  'properties': switch (fields['properties']) {
    final List<Object?> properties => [
      for (final field in properties)
        if (field case {
          'key': final String key,
          'label': final String label,
          'value': final String value,
        })
          {
            'key': key,
            'label': label,
            'value': value,
            'format': ?_textOrNull(field['format']),
          },
    ],
    _ => null,
  },
  'revision': 1,
  'timing': switch (fields['timing']) {
    final Map<String, Object?> timing => {
      'cutoff_at': switch (timing['cutoff_at']) {
        final String text when parseTimestamp(text) != null => text,
        _ => null,
      },
      'stop_duration': switch (timing['stop_duration']) {
        final int seconds => seconds,
        final double seconds
            when seconds.isFinite && seconds == seconds.roundToDouble() =>
          seconds.toInt(),
        _ => null,
      },
    },
    _ => null,
  },
};

/// [place] as `geo/itinerary-waypoints.json` writes one: each member only
/// where it holds something.
Map<String, Object?> _writtenPlace(ItineraryPlace place) => {
  'id': place.id,
  'lngLat': place.lngLat,
  'color': ?place.color,
  'glyph': ?place.glyph,
  'name': ?place.name,
  if (place.details case final details?) 'details': _writtenDetails(details),
};

Map<String, Object?> _writtenDetails(WaypointDetails details) => _present({
  'amenities': details.amenities,
  'description': details.description,
  'contact': switch (details.contact) {
    final contact? => _present({
      'address': contact.address,
      'bookingUrl': contact.bookingUrl,
      'email': contact.email,
      'openingHours': contact.openingHours,
      'phone': contact.phone,
      'website': contact.website,
    }),
    null => null,
  },
  'media': switch (details.media) {
    final media? => _present({
      'links': switch (media.links) {
        final links? => [
          for (final link in links) {'label': link.label, 'url': link.url},
        ],
        null => null,
      },
      'photos': switch (media.photos) {
        final photos? => [
          for (final photo in photos)
            _present({'caption': photo.caption, 'url': photo.url}),
        ],
        null => null,
      },
    }),
    null => null,
  },
  'properties': switch (details.properties) {
    final properties? => [
      for (final field in properties)
        _present({
          'format': field.format,
          'key': field.key,
          'label': field.label,
          'value': field.value,
        }),
    ],
    null => null,
  },
  'timing': switch (details.timing) {
    final timing? => _present({
      'cutoffAt': switch (timing.cutoffAt) {
        final instant? => _instant(instant),
        null => null,
      },
      'stopDuration': timing.stopDuration,
    }),
    null => null,
  },
});

/// [summary] as `geo.profile.characteristics` writes it.
Map<String, Object?> _writtenCharacteristics(ProfileCharacteristics summary) =>
    {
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
    };
