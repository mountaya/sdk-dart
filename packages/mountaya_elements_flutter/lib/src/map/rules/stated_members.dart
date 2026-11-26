import '../contracts/map_patch.dart';

/// Answers the members of [patch] that state a value, which is how a patch is
/// read before it is merged onto what a map holds (`map.engine.patch`).
///
/// A member never assigned is unstated: it names nothing, which is what a
/// caller forwards where it may not have a value, and it leaves the member
/// held as it is. Every member assigned is kept as written, `null`, `false`,
/// `0` and the empty string included, since each is a value a member may give
/// a meaning of its own: a paint property set to `null` goes back to the
/// style's default. Merged over what is held, the answer replaces each member
/// it states and adds one the map did not hold.
Map<String, Object?> statedMembers(MapPatch patch) => patch.stated;
