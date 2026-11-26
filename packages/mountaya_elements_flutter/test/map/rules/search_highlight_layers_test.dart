import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_elements_flutter/src/map/rules/search_highlight_layers.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

const HexColor _accent = HexColor(hex: '#1c7ed6');

/// What [highlight] draws: the ids of its layers, the image its pin names
/// and what its feature carries.
Map<String, Object?> _drawn(SearchHighlight highlight) {
  final (features, layers) = searchHighlightLayers(
    highlight,
    _accent,
    hasPointGlyph: true,
  );
  return {
    'layers': [for (final layer in layers) layer.id],
    'image': layers.firstOrNull?.layout['icon-image'],
    'properties': [for (final feature in features.features) feature.properties],
  };
}

void main() {
  test('a point of interest of no category, or of one the table does not '
      'style, is pinned as a place', () {
    final place = _drawn(const SearchPlaceHighlight([6.86, 45.83]));
    expect(place, {
      'layers': ['$searchHighlightSourceId-place'],
      'image': 'poi-icon-point-1c7ed6',
      'properties': [<String, Object?>{}],
    });
    expect(
      _drawn(const SearchPoiHighlight(point: [6.86, 45.83], category: null)),
      place,
    );
    expect(
      _drawn(
        const SearchPoiHighlight(
          point: [6.86, 45.83],
          category: data_schema.POICategory('NO_SUCH_CATEGORY'),
        ),
      ),
      place,
    );
    // A category the table styles is its own pin, carrying its category.
    expect(
      _drawn(
        const SearchPoiHighlight(
          point: [6.86, 45.83],
          category: data_schema.POICategory.hut,
        ),
      ),
      containsPair('properties', [
        {'category': 'HUT'},
      ]),
    );
  });
}
