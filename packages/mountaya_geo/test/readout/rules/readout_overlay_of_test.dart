import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

Layers _catalogue() => tile_schema.Layers.fromJson({
  'elevation': {
    'id': 'elevation',
    'tile_size': 512,
    'url': 'https://tiles.test/elevation.json',
  },
  'itineraries': _none,
  'zones': _none,
  'overlays': [
    {
      'children': [
        _overlay('snow', 'application/x-protobuf', {'fr': 'Neige'}),
      ],
      'id': 'classic',
      'locales': <String, Object?>{},
      'slug': 'conditions',
    },
    {
      'children': [_overlay('wind', 'image/png', {})],
      'id': 'stacked',
      'locales': <String, Object?>{},
      'slug': enrichmentCategorySlug,
    },
  ],
  'terrains': <Object?>[],
});

const Map<String, Object?> _none = {
  'capabilities': {
    'client': {'timestamp': false},
    'server': {'timestamp': false},
  },
  'content_type': 'application/x-protobuf',
  'id': 'none',
  'locales': <String, Object?>{},
  'slug': 'none',
  'sources': <Object?>[],
};

Map<String, Object?> _overlay(
  String slug,
  String type,
  Map<String, String> names,
) => {
  'capabilities': {
    'client': {'timestamp': false},
    'server': {'timestamp': false},
  },
  'content_type': type,
  'id': slug,
  'locales': {
    for (final MapEntry(:key, :value) in names.entries) key: {'name': value},
  },
  'slug': slug,
  'sources': <Object?>[],
};

void main() {
  test('a classic overlay reads its name in the language and its kind of '
      'tiles', () {
    expect(
      readoutOverlayOf(_catalogue(), 'snow', 'fr-CA'),
      const ReadoutOverlay(slug: 'snow', name: 'Neige', vector: true),
    );
    expect(readoutOverlayOf(_catalogue(), 'snow', 'de')?.name, 'snow');
  });

  test(
    'an enrichment, and a slug the catalogue lists nowhere, read as none',
    () {
      expect(readoutOverlayOf(_catalogue(), 'wind', 'en'), isNull);
      expect(readoutOverlayOf(_catalogue(), 'rain', 'en'), isNull);
    },
  );
}
