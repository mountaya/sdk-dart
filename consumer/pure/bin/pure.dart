/// A Dart command-line tool's view of the SDK: the two pure packages through their barrels
/// alone, resolved and compiled with no Flutter SDK (SPEC.md section 7).
library;

import 'dart:io';

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

void main() {
  const summit = GeoJsonPoint([6.8652, 45.8326]);
  const refuge = GeoJsonPoint([6.8435, 45.8501]);
  final meters = haversineMeters(summit.coordinates, refuge.coordinates);
  stdout.writeln('${summit.type} to ${refuge.type}: ${meters.round()} m');
}
