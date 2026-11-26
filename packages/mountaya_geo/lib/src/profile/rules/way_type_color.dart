import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../style/contracts/hex_color.dart';
import 'surface_color.dart';

/// The colour each way type paints a profile's way-type bar in, the
/// `wayTypes` `geo/profile-classification-colors.json` declares: blues for
/// cycle ways, greens for natural paths, oranges and reds for roads and
/// purples for pedestrian ways, a fixed scale rather than theme tokens, so a
/// legend reads the same under every brand.
const Map<rest_schema.WayType, HexColor> wayTypeColors = {
  rest_schema.WayType('construction'): HexColor(hex: '#f43f5e'),
  rest_schema.WayType('cycleway'): HexColor(hex: '#3b82f6'),
  rest_schema.WayType('ferry'): HexColor(hex: '#06b6d4'),
  rest_schema.WayType('footway'): HexColor(hex: '#8b5cf6'),
  rest_schema.WayType('path'): HexColor(hex: '#22c55e'),
  rest_schema.WayType('road'): HexColor(hex: '#f97316'),
  rest_schema.WayType('state-road'): HexColor(hex: '#ef4444'),
  rest_schema.WayType('steps'): HexColor(hex: '#6366f1'),
  rest_schema.WayType('street'): HexColor(hex: '#eab308'),
  rest_schema.WayType('track'): HexColor(hex: '#a16207'),
  rest_schema.WayType('unknown'): unclassifiedColor,
};

/// The colour a stretch of [wayType] paints a profile's way-type bar in
/// (`geo.profile.classification-colors`), [unclassifiedColor] for one the
/// table does not name, as it is for `unknown`.
HexColor wayTypeColor(rest_schema.WayType wayType) =>
    wayTypeColors[wayType] ?? unclassifiedColor;
