import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/rules/token_color.dart';
import 'package:mountaya_elements_flutter/src/renderer/widgets/map_readout_card.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../conformance/map/map_fixtures.dart';

/// The time zone the cards below are handed as the device's.
const String _zone = 'Europe/Paris';

/// A zone's name the tz database holds no zone of, which the device may still report.
const String _unknownZone = 'Mars/Olympus_Mons';

/// The text of every `Text` the cards below draw, in order.
List<String?> _texts(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((text) => text.data)
    .toList();

/// The moment the card writes for [instant], in English in [_zone].
String _moment(DateTime instant) =>
    formatDateTime(
      instant,
      ElementsScope.standard.locale,
      _zone,
      dateLength: DateLength.medium,
      timeLength: TimeLength.short,
    ) ??
    '';

void main() {
  testWidgets('the aspect is written in whole degrees beside its word, '
      'whatever slope unit the reader picked', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MapReadoutCard(
          instant: null,
          timeZone: _zone,
          readout: MapReadout(
            position: [6.8652, 45.9237],
            point: [120, 80],
            zoom: 14,
            terrain: TerrainReading(elevation: 2410, slope: 31, aspect: 123.4),
          ),
          units: UnitPreferences(
            language: 'en',
            slope: rest_schema.UnitSlope.percentage,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('123° · South-East'), findsOneWidget);
  });

  testWidgets('the moment is the map\'s pin as the card is drawn, and moves '
      'with it while the band stays the one read as the readout opened', (
    tester,
  ) async {
    final readout = MapReadout(
      position: const [6.8652, 45.9237],
      point: const [120, 80],
      zoom: 9,
      bandMin: 1,
      bandMax: 11,
      overlay: 'snow',
      layersManifest: tile_schema.Layers.fromJson(
        catalogueJson(classic: const ['snow']),
      ),
    );
    Widget card(DateTime? instant) => Directionality(
      textDirection: TextDirection.ltr,
      child: MapReadoutCard(
        readout: readout,
        instant: instant,
        timeZone: _zone,
        units: const UnitPreferences(language: 'en'),
      ),
    );
    final pin = DateTime.utc(2026, 3, 14, 6);
    final later = DateTime.utc(2026, 3, 15, 18, 30);

    await tester.pumpWidget(card(pin));
    await tester.pump();
    expect(find.text('As of ${_moment(pin)}'), findsOneWidget);
    final band = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .toList();

    await tester.pumpWidget(card(later));
    await tester.pump();
    expect(find.text('As of ${_moment(later)}'), findsOneWidget);
    expect(find.text('As of ${_moment(pin)}'), findsNothing);
    expect(
      tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .toList(),
      [
        for (final text in band)
          text == 'As of ${_moment(pin)}' ? 'As of ${_moment(later)}' : text,
      ],
      reason: 'every other row, the band among them, as it was',
    );
  });

  testWidgets('with none pinned, the moment is the minute the clock reads as '
      'the card is drawn', (tester) async {
    final readout = MapReadout(
      position: const [6.8652, 45.9237],
      point: const [120, 80],
      zoom: 9,
      bandMin: 1,
      bandMax: 11,
      overlay: 'snow',
      layersManifest: tile_schema.Layers.fromJson(
        catalogueJson(classic: const ['snow']),
      ),
    );
    await withClock(
      Clock.fixed(DateTime.utc(2026, 3, 14, 9, 30, 45)),
      () async {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MapReadoutCard(
              readout: readout,
              instant: null,
              timeZone: _zone,
              units: const UnitPreferences(language: 'en'),
            ),
          ),
        );
        await tester.pump();
      },
    );
    expect(
      find.text('As of ${_moment(DateTime.utc(2026, 3, 14, 9, 30))}'),
      findsOneWidget,
    );
  });

  testWidgets('a card drawn before the device\'s time zone is known writes no '
      'moment, never one in another zone, and writes it once the zone lands', (
    tester,
  ) async {
    final readout = MapReadout(
      position: const [6.8652, 45.9237],
      point: const [120, 80],
      zoom: 9,
      bandMin: 1,
      bandMax: 11,
      overlay: 'snow',
      layersManifest: tile_schema.Layers.fromJson(
        catalogueJson(classic: const ['snow']),
      ),
    );
    final pin = DateTime.utc(2026, 3, 14, 6);
    Widget card(String? timeZone) => Directionality(
      textDirection: TextDirection.ltr,
      child: MapReadoutCard(
        readout: readout,
        instant: pin,
        timeZone: timeZone,
        units: const UnitPreferences(language: 'en'),
      ),
    );
    final inUtc = formatDateTime(
      pin,
      ElementsScope.standard.locale,
      'UTC',
      dateLength: DateLength.medium,
      timeLength: TimeLength.short,
    );

    await tester.pumpWidget(card(null));
    await tester.pump();
    expect(find.textContaining('As of'), findsNothing);
    expect(find.text('As of $inUtc'), findsNothing);
    final unzoned = find.byType(Text).evaluate().length;

    await tester.pumpWidget(card(_zone));
    await tester.pump();
    expect(find.text('As of ${_moment(pin)}'), findsOneWidget);
    expect(_moment(pin), isNot(inUtc));
    // The moment is the one line the zone adds: the band was drawn before.
    expect(find.byType(Text).evaluate().length, unzoned + 1);
  });

  testWidgets('where the tz database holds no zone of the device\'s name, the '
      'band\'s moment is left out as a card holding no zone leaves it, never '
      'written empty or in UTC', (tester) async {
    final readout = MapReadout(
      position: const [6.8652, 45.9237],
      point: const [120, 80],
      zoom: 9,
      bandMin: 1,
      bandMax: 11,
      overlay: 'snow',
      layersManifest: tile_schema.Layers.fromJson(
        catalogueJson(classic: const ['snow']),
      ),
    );
    final pin = DateTime.utc(2026, 3, 14, 6);
    Widget card(String? timeZone) => Directionality(
      textDirection: TextDirection.ltr,
      child: MapReadoutCard(
        readout: readout,
        instant: pin,
        timeZone: timeZone,
        units: const UnitPreferences(language: 'en'),
      ),
    );
    expect(
      formatDateTime(pin, ElementsScope.standard.locale, _unknownZone),
      isNull,
    );

    await tester.pumpWidget(card(null));
    await tester.pump();
    final unzoned = _texts(tester);

    await tester.pumpWidget(card(_unknownZone));
    await tester.pump();
    expect(find.textContaining('As of'), findsNothing);
    expect(_texts(tester), unzoned);
  });

  testWidgets('a moment\'s own row that cannot be written is left out with the '
      'room laid before it', (tester) async {
    final overlaid = MapReadout(
      position: const [6.8652, 45.9237],
      point: const [120, 80],
      zoom: 9,
      overlay: 'snow',
      layersManifest: tile_schema.Layers.fromJson(
        catalogueJson(classic: const ['snow']),
      ),
    );
    const bare = MapReadout(
      position: [6.8652, 45.9237],
      point: [120, 80],
      zoom: 9,
    );
    final pin = DateTime.utc(2026, 3, 14, 6);
    Widget card(MapReadout readout, String? timeZone) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: MapReadoutCard(
          readout: readout,
          instant: pin,
          timeZone: timeZone,
          units: const UnitPreferences(language: 'en'),
        ),
      ),
    );
    double height() => tester.getSize(find.byType(MapReadoutCard)).height;

    await tester.pumpWidget(card(overlaid, _zone));
    await tester.pump();
    expect(find.text('As of ${_moment(pin)}'), findsOneWidget);
    final withMoment = height();
    await tester.pumpWidget(card(bare, _zone));
    await tester.pump();
    final withoutMoment = height();
    expect(withoutMoment, lessThan(withMoment));

    for (final zone in [null, _unknownZone]) {
      await tester.pumpWidget(card(overlaid, zone));
      await tester.pump();
      expect(find.textContaining('As of'), findsNothing, reason: '$zone');
      expect(height(), withoutMoment, reason: '$zone');
    }
  });

  testWidgets('a zone\'s window whose bounds cannot be written is left out '
      'whole, and the zone stays', (tester) async {
    final start = DateTime.utc(2026, 3, 14, 6);
    final end = DateTime.utc(2026, 3, 15, 18);
    final readout = MapReadout(
      position: const [6.8652, 45.9237],
      point: const [120, 80],
      zoom: 15,
      zone: ReadoutZone(
        name: 'Couloir',
        description: '',
        level: rest_schema.ZoneLevel.warning,
        startAt: start.millisecondsSinceEpoch ~/ 1000,
        endAt: end.millisecondsSinceEpoch ~/ 1000,
      ),
    );
    Widget card(String? timeZone) => Directionality(
      textDirection: TextDirection.ltr,
      child: MapReadoutCard(
        readout: readout,
        instant: null,
        timeZone: timeZone,
        units: const UnitPreferences(language: 'en'),
      ),
    );

    await tester.pumpWidget(card(_zone));
    await tester.pump();
    final window = 'Active ${_moment(start)} to ${_moment(end)}';
    expect(find.text(window), findsOneWidget);
    final zoned = _texts(tester);

    for (final zone in [null, _unknownZone]) {
      await tester.pumpWidget(card(zone));
      await tester.pump();
      expect(find.textContaining('Active'), findsNothing, reason: '$zone');
      expect(_texts(tester), [
        for (final text in zoned)
          if (text != window) text,
      ], reason: '$zone');
      expect(find.text('Couloir'), findsOneWidget, reason: '$zone');
    }
  });
  testWidgets("a zone's level is written in its level's colour, its word "
      'alone with no mark beside it', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MapReadoutCard(
          instant: null,
          timeZone: _zone,
          readout: MapReadout(
            position: [6.8652, 45.9237],
            point: [120, 80],
            zoom: 15,
            zone: ReadoutZone(
              name: 'Couloir',
              description: '',
              level: rest_schema.ZoneLevel.warning,
            ),
          ),
          units: UnitPreferences(language: 'en'),
        ),
      ),
    );
    await tester.pump();

    final level = tester.widget<Text>(find.text('Warning'));
    final colour = zoneLevelColors[rest_schema.ZoneLevel.warning];
    if (colour == null) fail('the contract names no colour for a warning');
    expect(level.style?.color, hexColor(HexColor(hex: colour)));
    // The word stands alone on its line, the room before it the zone's own.
    expect(
      tester.getTopLeft(find.text('Warning')).dx,
      tester.getTopLeft(find.text('Couloir')).dx,
    );
    expect(
      find.descendant(
        of: find.byType(MapReadoutCard),
        matching: find.byWidgetPredicate(
          (widget) => switch (widget) {
            DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle)) =>
              true,
            _ => false,
          },
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('the copy action stands beneath the coordinates, at their start, '
      'never beside them', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: MapReadoutCard(
            instant: null,
            timeZone: _zone,
            readout: MapReadout(
              position: [6.8652, 45.9237],
              point: [120, 80],
              zoom: 9,
            ),
            units: UnitPreferences(language: 'en'),
          ),
        ),
      ),
    );
    await tester.pump();

    final word = tester.getRect(find.text('Coordinates'));
    final coordinates = tester.getRect(find.text('45.9237°N 6.8652°E'));
    final copy = tester.getRect(find.text('Copy coordinates'));
    expect(coordinates.top, greaterThanOrEqualTo(word.bottom));
    expect(copy.top, greaterThanOrEqualTo(coordinates.bottom));
    expect(copy.left, coordinates.left);
    expect(word.left, coordinates.left);
  });
}
