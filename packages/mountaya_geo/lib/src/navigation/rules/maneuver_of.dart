import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// Every member of REST's `ManeuverType` this build spells, in the order of
/// their values: what the steps' adapters recognise a maneuver by, and what an
/// instruction has a key for.
const List<rest_schema.ManeuverType> navigationManeuvers = [
  rest_schema.ManeuverType.continue_,
  rest_schema.ManeuverType.depart,
  rest_schema.ManeuverType.enterRoundabout,
  rest_schema.ManeuverType.exitRoundabout,
  rest_schema.ManeuverType.goal,
  rest_schema.ManeuverType.keepLeft,
  rest_schema.ManeuverType.keepRight,
  rest_schema.ManeuverType.sharpLeft,
  rest_schema.ManeuverType.sharpRight,
  rest_schema.ManeuverType.slightLeft,
  rest_schema.ManeuverType.slightRight,
  rest_schema.ManeuverType.turnLeft,
  rest_schema.ManeuverType.turnRight,
  rest_schema.ManeuverType.unknown,
  rest_schema.ManeuverType.uturn,
];

/// The members by their REST spelling.
final Map<String, rest_schema.ManeuverType> _restManeuvers = {
  for (final maneuver in navigationManeuvers) maneuver.value: maneuver,
};

/// The members by their Data API spelling.
///
/// The transform is the contract's own: a REST member is its SDL member
/// lowercased with each underscore turned into a hyphen, so the SDL member is
/// the REST member uppercased with each hyphen turned into an underscore. Every
/// member is ASCII.
final Map<String, rest_schema.ManeuverType> _dataManeuvers = {
  for (final maneuver in navigationManeuvers)
    maneuver.value.toUpperCase().replaceAll('-', '_'): maneuver,
};

/// The maneuver [type] names as REST spells it: the member of the contract's
/// set it is, or `unknown` where this build spells no member that way, a member
/// the API added since or another surface's spelling (`TURN_LEFT`).
///
/// Matched exactly, letter case included.
rest_schema.ManeuverType maneuverOf(rest_schema.ManeuverType type) =>
    _restManeuvers[type.value] ?? rest_schema.ManeuverType.unknown;

/// The REST member the Data API's [type] names, as SCREAMING_SNAKE spells it:
/// `TURN_LEFT` is `turn-left`.
///
/// A value the Data API does not spell, a member it added since or REST's own
/// spelling (`turn-left`), reads as `unknown`, and so does a step that states
/// none.
rest_schema.ManeuverType dataManeuverOf(data_schema.ManeuverType? type) =>
    (type == null ? null : _dataManeuvers[type.value]) ??
    rest_schema.ManeuverType.unknown;
