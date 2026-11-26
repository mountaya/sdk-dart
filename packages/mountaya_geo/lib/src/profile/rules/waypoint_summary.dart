import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../units/contracts/unit_preferences.dart';
import '../contracts/waypoint_summary_words.dart';
import 'format_duration.dart';

/// What parts the summary's two clauses: a middle dot between two spaces.
const String _summarySeparator = ' · ';

/// What [waypoint] says about itself in one line when its author wrote no
/// description (`geo.profile.waypoint-summary`): two clauses at most, whether
/// it is equipped and when it can be used, joined by a middle dot between two
/// spaces, `Services · stop 15m`.
///
/// The services themselves are repeated as badges directly beneath, so the line
/// names none of them.
///
/// The first clause is [WaypointSummaryWords.amenities] where the place lists
/// any service. The second is one timing fact: its opening hours where its
/// contact states some, else its cut-off where [formatCutoffAt] can spell one,
/// else its planned stop as `formatDuration` states it for [units], where it
/// is one minute or more. A cut-off is an instant only the caller knows the
/// zone to print in, so the caller supplies its formatter as it supplies the
/// words; with none, the clause falls through to the stop. `null` where
/// neither clause has anything to say.
String? waypointSummary(
  rest_schema.ItineraryWaypoint waypoint,
  WaypointSummaryWords words,
  UnitPreferences units, {
  String Function(DateTime cutoffAt)? formatCutoffAt,
}) {
  final clauses = [
    if (waypoint.amenities.isNotEmpty) words.amenities,
    ?_timingClause(waypoint, words, units, formatCutoffAt),
  ];
  return clauses.isEmpty ? null : clauses.join(_summarySeparator);
}

/// The one timing fact the summary states: the opening hours, else the
/// cut-off, else the stop.
String? _timingClause(
  rest_schema.ItineraryWaypoint waypoint,
  WaypointSummaryWords words,
  UnitPreferences units,
  String Function(DateTime cutoffAt)? formatCutoffAt,
) {
  final openingHours = waypoint.contact?.opening_hours;
  if (openingHours != null && openingHours.isNotEmpty) {
    return words.openingHours(openingHours);
  }
  final cutoffAt = waypoint.timing?.cutoff_at;
  if (cutoffAt != null && formatCutoffAt != null) {
    return words.cutoffAt(formatCutoffAt(cutoffAt));
  }
  // A stop that rounds to no minute has no spelling, and a clause around none
  // is a bare word.
  final stop = formatDuration(
    waypoint.timing?.stop_duration?.toDouble(),
    units,
  );
  return stop.isEmpty ? null : words.stop(stop);
}
