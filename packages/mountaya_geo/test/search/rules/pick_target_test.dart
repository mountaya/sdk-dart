import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.search.pick` marks a point of interest as its category; these hold one
/// of no category and one of a category the style table lacks, which
/// `CONTRACT-GAPS.md` answers as the native SDKs do: the mark carries what the
/// payload states, and with no style of its category it is pinned as a place.
void main() {
  test('a point of interest of no category is flown to and marked with '
      'none', () {
    final pick = pickTarget(const SearchPoiPayload(point: [6.85, 45.84]));
    expect(
      pick.camera,
      const SearchPickFly(center: [6.85, 45.84], zoom: pointZoom),
    );
    expect(
      pick.mark,
      const SearchPoiHighlight(point: [6.85, 45.84], category: null),
    );
  });

  test('a point of interest of a category the style table lacks keeps it in '
      'its mark, and Geo styles none of it', () {
    const category = data_schema.POICategory('SNOW_CANNON');
    final pick = pickTarget(
      const SearchPoiPayload(point: [6.85, 45.84], category: category),
    );
    expect(
      pick.mark,
      const SearchPoiHighlight(point: [6.85, 45.84], category: category),
    );
    expect(poiStyleOf(category), isNull);
    expect(poiStyleOf(data_schema.POICategory.hut), isNotNull);
  });
}
