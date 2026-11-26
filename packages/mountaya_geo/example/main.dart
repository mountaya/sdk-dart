/// A rule over the wire's own values, a value written for its reader, and the machine every
/// navigation engine runs on, as the package's README writes them.
library;

import 'dart:io';

import 'package:mountaya_geo/mountaya_geo.dart';

Future<void> main() async {
  // A rule is a function over the wire's own values: a position is
  // [longitude, latitude].
  final line = [
    [6.8652, 45.9237],
    [6.8752, 45.9287],
    [6.9271, 45.9682],
  ];
  // A value is written for its reader, in their language and their units,
  // never the device's.
  const units = UnitPreferences(language: 'fr-FR');
  stdout.writeln(formatDistance(routeLengthMeters(line), units));

  // The machine every navigation engine runs on, following a route with the
  // positions you hand it.
  final navigation = RouteFollowingEngine<String>(
    route: (destination, signal) async => NavigationRoute(line: line),
  );
  navigation.start('Refuge du Couvercle');
  await navigation.subscribe().firstWhere(
    (state) => state.status == NavigationStatus.navigating,
  );
  navigation.setPosition(line[1]);
  stdout.writeln(
    formatDistance(navigation.state.progress?.toArrival.distance, units),
  );
  navigation.close();
}
