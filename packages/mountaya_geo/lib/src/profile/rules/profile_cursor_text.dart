import '../../units/contracts/unit_preferences.dart';
import '../../units/rules/format_elevation.dart';
import '../contracts/elevation_point.dart';
import 'format_distance.dart';

/// What a profile's cursor standing on [point] reads as to assistive
/// technologies: the distance along the itinerary, then the elevation, each
/// written in [units] and joined by a comma.
String profileCursorText(ElevationPoint point, UnitPreferences units) =>
    '${formatDistance(point.distance, units)}, '
    '${formatElevation(point.elevation, units)}';
