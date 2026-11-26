import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// The form a travel rate takes, as the wire spells it: `per-time` (`km/h`) or
/// `per-distance` (`min/km`).
///
/// The type is the printed one, aliased here so a consumer names it from the
/// units topic (SPEC.md section 3). It is an open vocabulary: a value this
/// build has never seen reads as the default its formatter names.
typedef UnitPace = rest_schema.UnitPace;
