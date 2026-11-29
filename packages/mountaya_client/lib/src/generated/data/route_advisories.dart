// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'road_access_restriction_info.dart';
import 'tollway_info.dart';

/// Route-level hazards a client should surface before committing a computed
/// route.
///
/// Each flag is decided by the matching info list when the routing engine
/// returns per-stretch data for the route, and by the warning the engine
/// attaches to the route when it does not. A flag can therefore be true while
/// its info list is empty. On `directions` and `suggestions`, a SKI_TOURING,
/// CROSS_COUNTRY_SKIING or SNOWSHOE_WALKING route never carries per-stretch
/// data, so its flags always come from the warning.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class RouteAdvisories {
  /// Creates a `RouteAdvisories` from the properties it is given.
  const RouteAdvisories({
    this.tollway,
    this.restrictedAccess,
    this.tollwayInfo,
    this.roadAccessInfo,
  });

  /// True when the route crosses at least one way that charges a toll for the
  /// activity's mode of travel.
  final core.bool? tollway;

  /// True when the route crosses at least one way carrying a genuine access
  /// restriction. PERMISSIVE grants access rather than restricting it, and
  /// AGRICULTURAL and FORESTRY are ordinary terrain on foot, so none of the
  /// three raises this flag where the routing engine returns per-stretch access
  /// data. Where it returns none, the flag follows the engine's route-level
  /// warning, which any access tag raises, those three included.
  final core.bool? restrictedAccess;

  /// The stretches that cross a tollway, referencing coordinate indices, and
  /// only those. Empty when there are none, or when the engine returned no
  /// per-stretch toll data (read `tollway` then).
  final core.List<TollwayInfo>? tollwayInfo;

  /// The stretches that carry an access tag, referencing coordinate indices,
  /// and only those. PERMISSIVE, AGRICULTURAL and FORESTRY stretches are listed
  /// too, as information. Empty when there are none, or when the engine
  /// returned no per-stretch access data (read `restrictedAccess` then).
  final core.List<RoadAccessRestrictionInfo>? roadAccessInfo;

  /// Reads a `RouteAdvisories` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static RouteAdvisories fromJson(core.Object? json) {
    final map = wire.object(json);
    return RouteAdvisories(
      tollway: wire.fieldOrNull(map, 'tollway', wire.boolean),
      restrictedAccess: wire.fieldOrNull(map, 'restrictedAccess', wire.boolean),
      tollwayInfo: wire.fieldOrNull(
        map,
        'tollwayInfo',
        wire.listOf(TollwayInfo.fromJson),
      ),
      roadAccessInfo: wire.fieldOrNull(
        map,
        'roadAccessInfo',
        wire.listOf(RoadAccessRestrictionInfo.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'tollway': ?tollway,
    'restrictedAccess': ?restrictedAccess,
    'tollwayInfo': ?wire.orNull(
      tollwayInfo,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
    'roadAccessInfo': ?wire.orNull(
      roadAccessInfo,
      (v0) => [for (final e0 in v0) e0.toJson()],
    ),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is RouteAdvisories &&
          other.tollway == tollway &&
          other.restrictedAccess == restrictedAccess &&
          wire.same(other.tollwayInfo, tollwayInfo) &&
          wire.same(other.roadAccessInfo, roadAccessInfo));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    tollway,
    restrictedAccess,
    wire.hashOf(tollwayInfo),
    wire.hashOf(roadAccessInfo),
  ]);
}
