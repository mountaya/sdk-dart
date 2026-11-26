import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../style/rules/trim_white_space.dart';
import '../../units/contracts/unit_preferences.dart';
import '../contracts/waypoint_summary_words.dart';
import 'waypoint_summary.dart';

/// The line a card states under [waypoint]'s name
/// (`geo.profile.waypoint-summary`): what its author wrote about it, its
/// description past the white space at its ends, or, where it has none or
/// only white space, what [waypointSummary] assembles from its record.
///
/// A description always wins, even a terse one, since an author who wrote
/// one chose it over anything a summary could say.
String? waypointHeadline(
  rest_schema.ItineraryWaypoint waypoint,
  WaypointSummaryWords words,
  UnitPreferences units, {
  String Function(DateTime cutoffAt)? formatCutoffAt,
}) {
  final description = trimWhiteSpace(waypoint.description ?? '');
  if (description.isNotEmpty) return description;
  return waypointSummary(
    waypoint,
    words,
    units,
    formatCutoffAt: formatCutoffAt,
  );
}
