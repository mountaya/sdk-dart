import 'dart:async';
import 'dart:isolate';

import 'package:timezone/data/latest_all.dart' as every_zone;
import 'package:timezone/timezone.dart' as tz;

/// The decode under way, which every call made meanwhile answers, or `null` where none is.
Future<void>? _preparing;

/// Installs the zone data `formatDateTime` reads, decoded on another isolate, so the first date or
/// time of day it writes in a zone other than Coordinated Universal Time decodes nothing on the
/// calling one.
///
/// `formatDateTime` places an instant in its zone through the tz database as `package:timezone`
/// carries it, about 431 KB, which it decodes on its first call in such a zone where no data set is
/// installed: some 4 ms on a desktop computer and several frames' worth on a phone, on whichever
/// isolate calls it, a UI's included. This decodes that data set by `Isolate.run`, which hands
/// the zones back to the calling isolate without a copy, and installs them there, as
/// `formatDateTime` would have; the calling isolate pays the install alone, some tens of
/// microseconds. An app calls it once its first frame is drawn, and need not wait for it.
///
/// A call where a data set is installed decodes nothing, and one made while a decode is under way
/// answers that decode's future. A data set installed before the decode ends, by the host or by a
/// `formatDateTime` that ran first and decoded on its own isolate, is kept, and the decode's is
/// dropped. A decode that fails installs nothing and completes all the same, so `formatDateTime`
/// decodes on its first call, as it does where nothing prepared it.
Future<void> prepareFormatDateTime() {
  if (tz.timeZoneDatabase.isInitialized) return Future<void>.value();
  return _preparing ??= _decodeElsewhere().whenComplete(
    () => _preparing = null,
  );
}

/// Decodes the full data set on another isolate, and installs it where none is installed yet.
Future<void> _decodeElsewhere() async {
  final List<tz.Location> zones;
  try {
    zones = await Isolate.run(_everyZone);
  } on Object {
    // A decode that fails leaves formatDateTime to decode on its first call, as it does
    // unprepared.
    return;
  }
  final database = tz.timeZoneDatabase;
  if (database.isInitialized) return;
  for (final zone in zones) {
    database.add(zone);
  }
  // As installing the data set on the calling isolate leaves it, `package:timezone`'s own
  // `initializeTimeZones`.
  tz.setLocalLocation(tz.UTC);
}

/// Every zone and link of the full data set, decoded on the isolate that runs it.
List<tz.Location> _everyZone() {
  every_zone.initializeTimeZones();
  return tz.timeZoneDatabase.locations.values.toList();
}
