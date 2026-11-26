import 'package:mountaya_tool/src/gates/rules/names.dart';
import 'package:test/test.dart';

void main() {
  test(
    'camelWords splits on capitals and keeps a run of capitals one word',
    () {
      expect(camelWords('onCameraChanged'), ['on', 'Camera', 'Changed']);
      expect(camelWords('IOStream'), ['IO', 'Stream']);
      expect(camelWords('ItinerarySegmentTable'), [
        'Itinerary',
        'Segment',
        'Table',
      ]);
      expect(camelWords('_private'), ['private']);
    },
  );

  test('snakeCase and namesFile read a file named after its declaration', () {
    expect(snakeCase('ItinerarySegmentTable'), 'itinerary_segment_table');
    expect(namesFile('poi_panel_rows', 'poiPanelRows'), isTrue);
    expect(namesFile('geojson', 'GeoJson'), isTrue);
    expect(namesFile('geo_equality', 'geoEquals'), isFalse);
  });

  test('capitalAcronym finds an acronym longer than two letters spelled in capitals', () {
    expect(capitalAcronym('HttpClient'), isNull);
    expect(capitalAcronym('IOStream'), isNull);
    expect(capitalAcronym('loadHTTPURL'), 'HTTPURL');
    expect(capitalAcronym('HTTPClient'), 'HTTP');
    expect(capitalAcronym('GeoJSON'), 'JSON');
    expect(capitalAcronym('toUTF8'), 'UTF');
  });

  test('the casing predicates', () {
    expect(isSnakeCase('poi_panel_rows'), isTrue);
    expect(isSnakeCase('PoiPanel'), isFalse);
    expect(isUpperCamelCase('PoiPanel'), isTrue);
    expect(isLowerCamelCase('poiPanelRows'), isTrue);
    expect(isLowerCamelCase('MAX_VALUE'), isFalse);
  });
}
