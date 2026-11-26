import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../data/contracts/waypoint_details_property.dart';
import 'linked_web_address.dart';

/// The address a renderer may anchor a place's custom field, [property], by
/// (`geo.profile.waypoint-property-value`): its value past the white space at
/// its ends, only where the field is declared a `url` and that value is a web
/// address (`isWebAddress`), else `null`.
///
/// The declared format is not enough on its own: a renderer told a value is a
/// link anchors it, so a `url` field holding `javascript:` would be a script a
/// reader taps. The format says what the author meant and the value what it
/// is, and a link needs both.
String? waypointPropertyLink(WaypointDetailsProperty property) {
  if (property.format != rest_schema.WaypointPropertyFormat.url) {
    return null;
  }
  return linkedWebAddress(property.value);
}
