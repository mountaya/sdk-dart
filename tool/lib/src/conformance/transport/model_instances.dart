/// Instances of the contract's types built from `sdk/model.json`, for the tests that hold each
/// unit's printed types to the JSON the contract describes: every property present, every value
/// the first its type allows (SPEC.md section 3).
library;

import 'dart:convert';

/// [json] as `jsonDecode` would answer it.
Object? decodedJson(Object? json) => jsonDecode(jsonEncode(json));

Map<String, Object?> _map(Object? json) => json as Map<String, Object?>;

List<Object?> _list(Object? json) => (json as List<Object?>?) ?? const [];

/// The builder of one instance of a type from its description in the model: every property
/// present, every value the first its type allows, so a round trip exercises every reader
/// and writer.
final class ModelInstances {
  /// The instances of an OpenAPI [surface] of the model, `rest` or `tiles`.
  ModelInstances.openApi(Map<String, Object?> surface)
    : schemas = {
        for (final schema in _list(surface['schemas']).map(_map))
          schema['name'] as String: schema,
      },
      objects = const {},
      inputs = const {},
      enums = const {},
      scalars = const {};

  /// The instances of the model's Data API [surface].
  ModelInstances.data(Map<String, Object?> surface)
    : schemas = const {},
      objects = _byName(surface['objects']),
      inputs = _byName(surface['inputs']),
      enums = _byName(surface['enums']),
      scalars = _byName(surface['scalars']);

  static Map<String, Map<String, Object?>> _byName(Object? list) => {
    for (final item in _list(list).map(_map)) item['name'] as String: item,
  };

  /// The surface's components, by name.
  final Map<String, Map<String, Object?>> schemas;

  /// The Data API's object types, by name.
  final Map<String, Map<String, Object?>> objects;

  /// The Data API's input types, by name.
  final Map<String, Map<String, Object?>> inputs;

  /// The Data API's enums, by name.
  final Map<String, Map<String, Object?>> enums;

  /// The Data API's scalars, by name.
  final Map<String, Map<String, Object?>> scalars;

  static const int _depth = 6;

  /// An instance of the component [name].
  Object? ofComponent(String name, [int depth = 0]) {
    final schema = schemas[name];
    if (schema == null) throw StateError('no component $name');
    switch (schema['kind']) {
      case 'object':
        return _object(_list(schema['properties']), depth);
      case 'enum':
        return _map(_list(schema['members']).first)['value'];
      case 'union':
        final member = _map(_list(schema['members']).first);
        return ofComponent(member['type'] as String, depth);
      case 'alias':
        return _of(_map(schema['type']), depth);
      case 'geojson':
        return switch (schema['geometry']) {
          'LineString' => {
            'type': 'LineString',
            'coordinates': [
              [6.5, 45.5],
              [6.75, 45.25, 1200.5],
            ],
          },
          'Polygon' => {
            'type': 'Polygon',
            'coordinates': [
              [
                [6.5, 45.5],
                [6.75, 45.5],
                [6.75, 45.25],
                [6.5, 45.5],
              ],
            ],
          },
          'MultiPoint' => {
            'type': 'MultiPoint',
            'coordinates': [
              [6.5, 45.5],
            ],
          },
          'MultiLineString' => {
            'type': 'MultiLineString',
            'coordinates': [
              [
                [6.5, 45.5],
                [6.75, 45.25],
              ],
            ],
          },
          'MultiPolygon' => {
            'type': 'MultiPolygon',
            'coordinates': [
              [
                [
                  [6.5, 45.5],
                  [6.75, 45.5],
                  [6.5, 45.5],
                ],
              ],
            ],
          },
          'GeometryCollection' => {
            'type': 'GeometryCollection',
            'geometries': [
              {
                'type': 'Point',
                'coordinates': [6.5, 45.5],
              },
            ],
          },
          _ => {
            'type': 'Point',
            'coordinates': [6.5, 45.5],
          },
        };
    }
    throw StateError('no instance of a ${schema['kind']}');
  }

  Map<String, Object?> _object(List<Object?> properties, int depth) => {
    for (final property in properties.map(_map))
      if (property['required'] == true || depth < _depth)
        property['name'] as String: switch (property['discriminatorValue']) {
          final String value => value,
          _ => _of(_map(property['type']), depth + 1),
        },
  };

  Object? _of(Map<String, Object?> type, int depth) {
    if (type.containsKey('const')) return type['const'];
    switch (type['kind']) {
      case 'string':
        if (type['enum'] case final List<Object?> values) return values.first;
        return switch (type['format']) {
          'date-time' => '2026-03-14T09:26:53.125Z',
          'uri' => 'https://mountaya.com/a',
          _ => 'text',
        };
      case 'integer':
        if (type['enum'] case final List<Object?> values) return values.first;
        return 7;
      case 'number':
        return 1.5;
      case 'boolean':
        return true;
      case 'array':
        return depth < _depth
            ? [_of(_map(type['items']), depth + 1)]
            : <Object?>[];
      case 'map':
        return depth < _depth
            ? {'key': _of(_map(type['values']), depth + 1)}
            : <String, Object?>{};
      case 'object':
        return _object(_list(type['properties']), depth);
      case 'union':
        return _of(_map(_list(type['members']).first), depth);
      case 'ref':
        return ofComponent(type['name'] as String, depth);
      case 'null':
        return null;
      case 'any':
        return {'any': 1};
    }
    throw StateError('no instance of a ${type['kind']}');
  }

  /// An instance of the Data API object or input type [name].
  Object? ofDataObject(String name, [int depth = 0]) {
    final object = objects[name] ?? inputs[name];
    if (object == null) throw StateError('no Data API type $name');
    return {
      for (final field in _list(object['fields']).map(_map))
        if (field['required'] == true || depth < _depth)
          field['name'] as String: _ofData(_map(field['type']), depth + 1),
    };
  }

  Object? _ofData(Map<String, Object?> type, int depth) {
    if (type['kind'] == 'array') {
      return depth < _depth
          ? [_ofData(_map(type['items']), depth + 1)]
          : <Object?>[];
    }
    final name = type['name'] as String;
    if (scalars[name] case final scalar?) {
      return switch (name) {
        'Boolean' => true,
        'Float' => 1.5,
        'Int' => 7,
        'ID' || 'String' => 'text',
        _ => switch (_map(scalar['wire'])['kind']) {
          'geojson' => {
            'type': 'Point',
            'coordinates': [6.5, 45.5],
          },
          _ => switch (_map(scalar['wire'])['format']) {
            'date-time' => '2026-03-14T09:26:53.125Z',
            'uri' => 'https://mountaya.com/a',
            _ => 'text',
          },
        },
      };
    }
    if (enums[name] case final enumeration?) {
      return _map(_list(enumeration['members']).first)['name'];
    }
    return ofDataObject(name, depth);
  }

  /// A webhook delivery of [type] carrying [object].
  Map<String, Object?> webhook(String type, Object? object) => {
    'id': 'e1',
    'object': 'webhook_event',
    'type': type,
    'api_version': 'v0.8.0',
    'created_at': '2026-03-14T09:26:53.000Z',
    'organization_id': 'o1',
    'task': 'a.task',
    'related_object': {'type': 'organization', 'id': 'o1'},
    'data': {'object': object},
    'request': {'id': 'r1'},
    'actor': {'type': 'user', 'user_id': 'u1'},
  };
}
