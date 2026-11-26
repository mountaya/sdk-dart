import 'package:meta/meta.dart';

import '../contracts/hovered_itinerary.dart';

/// The property a drawn itinerary's feature names its leg by, the
/// `segmentProperty` `geo/hovered-itinerary.json` declares.
///
/// It is Geo's own, and no library a consumer imports publishes it, as neither
/// native SDK does.
@internal
const String segmentIdProperty = 'segment_id';

/// The property a drawn itinerary's feature names its place by, the
/// `waypointProperty` `geo/hovered-itinerary.json` declares.
///
/// It is Geo's own, and no library a consumer imports publishes it, as neither
/// native SDK does.
@internal
const String waypointIdProperty = 'waypoint_id';

/// What a pointer is over, read from the [properties] of the features under
/// it, topmost first (`geo.layers.hovered-itinerary`): the first leg and the
/// first place they name.
///
/// Each is read from a feature's [segmentIdProperty] and [waypointIdProperty]
/// properties, as a string that is not empty, and never from the feature's own
/// id: the itinerary's vector tiles leave that unset, so a read of it would
/// find nothing under the pointer, ever. A feature naming neither, or naming
/// one by a value that is no id, gives way to the next, and a feature naming
/// both answers both: a place standing on its own leg is one answer to two
/// questions. A feature that carries no properties is handed over as an empty
/// map.
HoveredItinerary hoveredItinerary(List<Map<String, Object?>> properties) {
  String? segmentId;
  String? waypointId;
  for (final feature in properties) {
    segmentId ??= _idOn(feature, segmentIdProperty);
    waypointId ??= _idOn(feature, waypointIdProperty);
  }
  return HoveredItinerary(segmentId: segmentId, waypointId: waypointId);
}

/// The id a feature's property [name] names, a string that is not empty, or
/// `null`.
String? _idOn(Map<String, Object?> properties, String name) =>
    switch (properties[name]) {
      final String id when id.isNotEmpty => id,
      _ => null,
    };
