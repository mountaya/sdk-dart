import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:test/test.dart';

/// `geo.style.itinerary-stroke` states seven cases of well-formed paints; these
/// hold the edges `CONTRACT-GAPS.md` answers: every table, dash and colour is
/// written as held, as the first SDK writes them, and a casing takes no colour.
void main() {
  test('an empty, an odd-length and an unordered width table are written as '
      'held', () {
    for (final stops in [
      <double>[],
      <double>[7, 2, 10],
      <double>[16, 5, 7, 2],
    ]) {
      final style = itineraryStrokeStyle(
        const ItineraryStroke.line('#2b8a3e'),
        paint: MapPaint.standard.copyWith(
          itinerary: MapPaint.standard.itinerary.copyWith(
            lineWidthStops: stops,
          ),
        ),
      );
      expect(style.paint['line-width'], [
        'interpolate',
        ['linear'],
        ['zoom'],
        ...stops,
      ], reason: '$stops');
    }
  });

  test('an empty dash is written as held', () {
    final style = itineraryStrokeStyle(
      const ItineraryStroke.dashed('#2b8a3e'),
      paint: MapPaint.standard.copyWith(
        itinerary: MapPaint.standard.itinerary.copyWith(dashArray: []),
      ),
    );
    expect(style.paint['line-dasharray'], isEmpty);
  });

  test('a colour that does not parse is written as given', () {
    expect(
      itineraryStrokeStyle(
        const ItineraryStroke.line('not a colour'),
      ).paint['line-color'],
      'not a colour',
    );
    final casing = itineraryStrokeStyle(
      const ItineraryStroke.casing(),
      paint: MapPaint.standard.copyWith(
        itinerary: MapPaint.standard.itinerary.copyWith(casingColor: '#zzz'),
      ),
    );
    expect(casing.paint['line-color'], '#zzz');
  });

  test("a casing takes the paint's colour, having none of its own", () {
    expect(const ItineraryStroke.casing().color, isNull);
    expect(
      itineraryStrokeStyle(const ItineraryStroke.casing()).paint['line-color'],
      MapPaint.standard.itinerary.casingColor,
    );
  });
}
