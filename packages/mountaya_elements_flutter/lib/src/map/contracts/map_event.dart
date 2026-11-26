/// What a map tells its host, which `MapEngine.events()` hands each listener in
/// order.
///
/// The family is closed and never exhaustive: `abstract final` keeps every
/// kind in this library, and a host's `switch` over one ends in a default
/// arm, since a later release may tell more.
library;

import 'package:meta/meta.dart';
import 'package:mountaya_client/tile_schema.dart' as tile_schema;
// ignore: implementation_imports
import 'package:mountaya_geo/src/geodesy/rules/geo_equals.dart';

import 'map_tap.dart';
import 'queried_feature.dart';

part 'map_event_access_refused.dart';
part 'map_event_access_restored.dart';
part 'map_event_feature_hover.dart';
part 'map_event_feature_tap.dart';
part 'map_event_layers_change.dart';
part 'map_event_long_tap.dart';
part 'map_event_tap.dart';
part 'map_event_failure.dart';

/// What a map tells its host: a gesture on the map, the features a hovering
/// pointer is over, a refusal of access and its end, a failure of one of the
/// map's own requests, and a change of the layers catalogue it holds.
///
/// A gesture's position is the place under the pointer, `[longitude,
/// latitude]`, its longitude brought within [-180, 180] only where the
/// renderer read it past that range, and a gesture an edit in progress took is
/// told to nobody (`map.events.pointer`). Two events are equal where they are
/// of one kind and hold the same.
@immutable
abstract final class MapEvent {
  const MapEvent._();
}
