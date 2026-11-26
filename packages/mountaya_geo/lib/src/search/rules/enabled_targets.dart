import 'package:mountaya_client/data_schema.dart' as data_schema;

/// Every branch this build can enable, one flag of the Data API's search
/// targets each.
const List<data_schema.SearchTarget> _enabledBranches = [
  data_schema.SearchTarget.places,
  data_schema.SearchTarget.pois,
  data_schema.SearchTarget.ways,
  data_schema.SearchTarget.itineraries,
  data_schema.SearchTarget.collections,
  data_schema.SearchTarget.zones,
];

/// The targets of a search request that asks the branch [branch] alone
/// (`geo.search.section-order`): its flag true and every other flag false, each
/// stated, so the request says what it asks whatever the API's defaults.
///
/// `null` for a branch this build cannot enable, one the contract added after
/// it, which no request of it can ask. Every branch is named, so a target the
/// contract adds is one more case here rather than a section that renders and
/// is always empty.
data_schema.SearchTargetsInput? enabledTargets(
  data_schema.SearchTarget branch,
) {
  if (!_enabledBranches.contains(branch)) return null;
  return data_schema.SearchTargetsInput(
    places: branch == data_schema.SearchTarget.places,
    pois: branch == data_schema.SearchTarget.pois,
    ways: branch == data_schema.SearchTarget.ways,
    itineraries: branch == data_schema.SearchTarget.itineraries,
    collections: branch == data_schema.SearchTarget.collections,
    zones: branch == data_schema.SearchTarget.zones,
  );
}
