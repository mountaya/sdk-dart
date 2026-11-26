import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/itinerary_sparkline.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

final ElevationSeries _series = buildElevationSeries(
  const GeoJsonLineString([
    [6.0, 45.0, 1000],
    [6.01, 45.0, 1200],
    [6.02, 45.0, 1100],
  ]),
);

void main() {
  testWidgets('fills the box it is given', (tester) async {
    await tester.pumpWidget(
      Center(
        child: SizedBox(
          width: 96,
          height: 24,
          child: ItinerarySparkline(
            series: _series,
            lit: const ProfileRange(from: 0, to: 500),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(ItinerarySparkline)), const Size(96, 24));
  });

  testWidgets('is 24 high where its height is unbounded', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            SizedBox(width: 120, child: ItinerarySparkline(series: _series)),
          ],
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(ItinerarySparkline)),
      const Size(120, 24),
    );
  });

  testWidgets('draws a series with no altitude as nothing', (tester) async {
    await tester.pumpWidget(
      Center(
        child: SizedBox(
          width: 96,
          height: 24,
          child: ItinerarySparkline(
            series: buildElevationSeries(null),
            color: 'not a colour',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('paints on a layer of its own', (tester) async {
    await tester.pumpWidget(
      Center(
        child: SizedBox(
          width: 96,
          height: 24,
          child: ItinerarySparkline(series: _series),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(ItinerarySparkline),
        matching: find.byType(RepaintBoundary),
      ),
      findsOneWidget,
    );
  });
}
