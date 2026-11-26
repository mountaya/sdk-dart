/// A first call, as the package's README makes it: a Map Studio API operation, a Data API
/// operation narrowed to the fields it selects, and an error read by its class.
library;

import 'dart:io';

import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';

Future<void> main() async {
  final client = Mountaya(
    credential: .publishable(
      key: 'pk_live_0a1b',
      sessionToken: .value('sess_2c3d'),
    ),
    language: 'fr',
  );

  // A Map Studio API operation, named by the contract's `operationId`.
  final itinerary = await client.studio.itineraries.getItinerary(
    itinerary_id: 'itn_4e5f',
  );
  stdout.writeln('${itinerary.data.name} ${itinerary.requestId}');

  // A Data API operation, its document narrowed to the fields it selects.
  final places = await client.data.geocode(
    input: data_schema.GeocodeInput(query: 'Chamonix'),
    select: {
      'places': {'name': true},
    },
  );
  stdout.writeln(places.places?.firstOrNull?.name);

  try {
    await client.studio.zones.getZone(zone_id: 'zon_8c9d');
  } on NotFoundException catch (failure) {
    stdout.writeln('gone ${failure.requestId}');
  }
  await client.close();
}
