import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_elements_flutter/src/renderer/widgets/waypoint_card.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

const String _epoch = '1970-01-01T00:00:00.000Z';

/// The place a card states, read as the data layer reads a waypoint.
ItineraryPlace _place(Map<String, Object?> fields) => itineraryWaypoints([
  rest_schema.ItineraryWaypoint.fromJson({
    'amenities': const <String>[],
    'created_at': _epoch,
    'created_by': {'id': 'user'},
    'geojson': {
      'type': 'Point',
      'coordinates': [6.01, 45.0],
    },
    'id': 'hut',
    'itinerary_id': 'itin',
    'mode': 'point',
    'name': 'Refuge du Goûter',
    'position': 0,
    'revision': 1,
    ...fields,
  }),
]).single;

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 360, child: child),
    ),
  ),
);

void main() {
  testWidgets('a place that records nothing says so', (tester) async {
    await tester.pumpWidget(_host(WaypointCard(place: _place(const {}))));
    expect(find.text('Refuge du Goûter'), findsOneWidget);
    expect(find.text('Nothing recorded yet'), findsOneWidget);
  });

  testWidgets('states the services and the contact, a link tapped handed on', (
    tester,
  ) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      _host(
        WaypointCard(
          place: _place(const {
            'amenities': ['water', 'food'],
            'contact': {
              'address': null,
              'booking_url': null,
              'email': null,
              'opening_hours': null,
              'phone': '+33 4 50 00 00 00',
              'website': 'https://refuge.example',
            },
          }),
          onLinkTap: tapped.add,
        ),
      ),
    );
    expect(find.text('Nothing recorded yet'), findsNothing);
    expect(find.text('Services'), findsWidgets);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Contact'), findsOneWidget);
    await tester.tap(find.text('https://refuge.example'));
    expect(tapped, ['https://refuge.example']);
  });

  testWidgets('a photo is drawn by the app where it hands a builder', (
    tester,
  ) async {
    final drawn = <String>[];
    await tester.pumpWidget(
      _host(
        WaypointCard(
          place: _place(const {
            'media': {
              'links': null,
              'photos': [
                {'url': 'https://refuge.example/photo.jpg'},
              ],
            },
          }),
          photoBuilder: (context, photo) {
            drawn.add(photo.url);
            return const SizedBox(height: 40);
          },
        ),
      ),
    );
    expect(find.text('Photos and links'), findsOneWidget);
    expect(drawn, ['https://refuge.example/photo.jpg']);
  });

  testWidgets('a link opens in the app the device opens it in by default', (
    tester,
  ) async {
    const codec = StandardMessageCodec();
    const channel =
        'dev.flutter.pigeon.mountaya_elements_flutter.LinkHostApi.openUrl';
    final opened = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMessageHandler(channel, (message) async {
      opened.add((codec.decodeMessage(message) as List<Object?>).single);
      return codec.encodeMessage([true]);
    });
    addTearDown(() => messenger.setMockMessageHandler(channel, null));
    await tester.pumpWidget(
      _host(
        WaypointCard(
          place: _place(const {
            'contact': {
              'address': null,
              'booking_url': null,
              'email': null,
              'opening_hours': null,
              'phone': null,
              'website': 'https://refuge.example',
            },
          }),
        ),
      ),
    );
    await tester.tap(find.text('https://refuge.example'));
    await tester.pump();
    expect(opened, ['https://refuge.example']);
  });
}
