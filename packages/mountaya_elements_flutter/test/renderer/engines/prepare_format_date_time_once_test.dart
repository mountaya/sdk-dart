import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_elements_flutter/src/renderer/engines/prepare_format_date_time_once.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

/// A place a card states, read as the data layer reads a waypoint.
ItineraryPlace _place() => itineraryWaypoints([
  rest_schema.ItineraryWaypoint.fromJson({
    'amenities': const <String>[],
    'created_at': '1970-01-01T00:00:00.000Z',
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
  }),
]).single;

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: Directionality(textDirection: TextDirection.ltr, child: child),
);

void main() {
  var prepared = 0;
  final standing = formatDateTimePreparation;
  setUp(() {
    prepared = 0;
    formatDateTimePreparation = () async => prepared += 1;
    debugForgetFormatDateTimePreparation();
  });
  tearDown(() => formatDateTimePreparation = standing);

  testWidgets('the scope has Geo prepare its dates once its first frame is '
      'drawn, and once in the process', (tester) async {
    int? whileBuilding;
    await tester.pumpWidget(
      _host(
        MountayaScope(
          child: Builder(
            builder: (context) {
              whileBuilding = prepared;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(whileBuilding, 0, reason: 'no frame waits on the dates');
    expect(prepared, 1);

    await tester.pumpWidget(
      _host(
        MountayaScope(
          statement: const ElementsScopeStatement(
            language: rest_schema.Language.fr,
          ),
          child: WaypointCard(place: _place()),
        ),
      ),
    );
    await tester.pump();
    expect(prepared, 1);
  });

  testWidgets('a card drawn with no scope above it has them prepared too', (
    tester,
  ) async {
    await tester.pumpWidget(_host(WaypointCard(place: _place())));
    expect(prepared, 1);
    await tester.pumpWidget(_host(WaypointCard(place: _place())));
    expect(prepared, 1);
  });
}
