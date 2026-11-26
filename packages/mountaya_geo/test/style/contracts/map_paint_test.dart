import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

void main() {
  test('a member changed on a copy leaves every other as shipped', () {
    final standard = MapPaint.standard;
    final paint = standard.copyWith(
      itinerary: standard.itinerary.copyWith(casingColor: '#1b1b1b'),
      layerRanks: {...standard.layerRanks, 'acme_avalanche': 40},
    );

    expect(paint.itinerary.casingColor, '#1b1b1b');
    expect(paint.itinerary.lineWidthStops, standard.itinerary.lineWidthStops);
    expect(paint.layerRanks['acme_avalanche'], 40);
    expect(paint.layerRanks['itinerary_lines'], 50);
    expect(paint.segments, standard.segments);
    expect(paint, isNot(standard));
    expect(
      standard.copyWith(itinerary: standard.itinerary.copyWith()),
      standard,
    );
  });

  test('a copy keeps its own tables, whatever the caller changes later', () {
    final ranks = {'mine': 1};
    final palette = ['#000000'];
    final paint = MapPaint.standard.copyWith(
      layerRanks: ranks,
      segments: MapPaint.standard.segments.copyWith(palette: palette),
    );
    ranks['mine'] = 2;
    palette.add('#ffffff');

    expect(paint.layerRanks, {'mine': 1});
    expect(paint.segments.palette, ['#000000']);
    expect(() => paint.layerRanks['x'] = 1, throwsUnsupportedError);
  });

  test('two paints holding the same numbers are equal and hash alike', () {
    final a = MapPaint.standard.copyWith(
      itinerary: MapPaint.standard.itinerary.copyWith(dashArray: [2, 2]),
    );
    expect(a, MapPaint.standard);
    expect(a.hashCode, MapPaint.standard.hashCode);
    expect(
      MapPaint.standard.itinerary.copyWith(casingOpacity: -0.0),
      isNot(MapPaint.standard.itinerary.copyWith(casingOpacity: 0)),
    );
  });

  // `geo.style.map-paint`: a band keyed by a member every JavaScript object
  // has is left out of a patch, as the first SDK's merge leaves it out, and
  // every other band is added.
  test('a band named as a JavaScript prototype member is left out, and '
      'every other added', () {
    final paint = MapPaint.standard.copyWith(
      layerRanks: {
        ...MapPaint.standard.layerRanks,
        '__proto__': 61,
        'constructor': 62,
        'prototype': 63,
        'acme_avalanche': 45,
      },
    );
    expect(paint.layerRanks.containsKey('__proto__'), isFalse);
    expect(paint.layerRanks.containsKey('constructor'), isFalse);
    expect(paint.layerRanks.containsKey('prototype'), isFalse);
    expect(paint.layerRanks['acme_avalanche'], 45);
    expect(paint.layerRanks['itinerary_lines'], 50);
  });
}
