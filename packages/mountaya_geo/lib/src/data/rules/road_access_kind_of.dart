import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../style/rules/ascii_lowercase.dart';
import '../contracts/road_access_kind.dart';

/// The kind each access value the contract names is shown as, keyed by the
/// value as REST spells it (`geo.data.road-access-kinds`).
///
/// A value of no kind maps to `null`: `permissive`, `agricultural` and
/// `forestry` grant passage or are ordinary terrain on foot, which is
/// information and never a hazard. A value it does not name is shown as
/// [RoadAccessKind.restricted] by [roadAccessKindOf].
const Map<rest_schema.RoadAccessRestrictionType, RoadAccessKind?>
roadAccessValueKinds = {
  rest_schema.RoadAccessRestrictionType.no: RoadAccessKind.forbidden,
  rest_schema.RoadAccessRestrictionType.private: RoadAccessKind.private,
  rest_schema.RoadAccessRestrictionType.permit: RoadAccessKind.permit,
  rest_schema.RoadAccessRestrictionType.service: RoadAccessKind.service,
  rest_schema.RoadAccessRestrictionType.destination: RoadAccessKind.localAccess,
  rest_schema.RoadAccessRestrictionType.customers: RoadAccessKind.localAccess,
  rest_schema.RoadAccessRestrictionType.delivery: RoadAccessKind.localAccess,
  rest_schema.RoadAccessRestrictionType.restricted: RoadAccessKind.restricted,
  rest_schema.RoadAccessRestrictionType.unknown: RoadAccessKind.restricted,
  rest_schema.RoadAccessRestrictionType.permissive: null,
  rest_schema.RoadAccessRestrictionType.agricultural: null,
  rest_schema.RoadAccessRestrictionType.forestry: null,
};

/// The kind of a value [roadAccessValueKinds] does not name, so a restriction
/// added to the vocabulary later still shows.
const RoadAccessKind _unnamedValueKind = RoadAccessKind.restricted;

/// The kind a stretch is shown as from the access [values] REST answers for
/// it: the most severe kind among them, whatever their order, or `null` where
/// no value names one, an empty list included (`geo.data.road-access-kinds`).
///
/// Each value reads through [roadAccessValueKinds], a value it does not name
/// as [RoadAccessKind.restricted]. Its ASCII capitals are folded and nothing
/// else, never by a locale's case rules, so `PRIVATE` is `private`. The Data
/// API's values are read by [roadAccessKindOfDataApi], by the same rule.
RoadAccessKind? roadAccessKindOf(
  Iterable<rest_schema.RoadAccessRestrictionType> values,
) => _mostSevereKindOf(values);

/// The kind a stretch is shown as from the access [values] the Data API
/// answers for it, by the rule [roadAccessKindOf] reads REST's by: the Data
/// API's `PRIVATE` is REST's `private` (`geo.data.road-access-kinds`).
///
/// Dart has no overloading, so the Data API's spelling takes a name of its
/// own, as `sdk-kotlin` names its JVM signature.
RoadAccessKind? roadAccessKindOfDataApi(
  Iterable<data_schema.RoadAccessRestrictionType> values,
) => _mostSevereKindOf(values);

/// The most severe kind among [values], each the text either surface writes,
/// or `null` where none names one.
RoadAccessKind? _mostSevereKindOf(Iterable<String> values) {
  RoadAccessKind? mostSevere;
  for (final value in values) {
    final key = rest_schema.RoadAccessRestrictionType(asciiLowercase(value));
    final kind = roadAccessValueKinds.containsKey(key)
        ? roadAccessValueKinds[key]
        : _unnamedValueKind;
    if (kind == null) continue;
    if (mostSevere == null || kind.index < mostSevere.index) {
      mostSevere = kind;
    }
  }
  return mostSevere;
}
