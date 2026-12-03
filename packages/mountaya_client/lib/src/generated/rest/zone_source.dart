// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'activity_slug.dart';
import 'range_type.dart';
import 'zone_source_kind.dart';

/// Provenance for a computed zone: the generative inputs its polygon is
/// computed from, in place of client-supplied geometry. Present (and echoed
/// back) for a computed zone; null for a zone drawn by hand. The polygon is
/// computed on create and recomputed only by a `patchZone` that sends this
/// object again, which is how a zone is refreshed, and there is no separate
/// recompute endpoint. A `patchZone` sending `geojson` replaces the area and
/// clears this object, one sending `source: null` clears it and keeps the area,
/// and every other write keeps both.
///
/// A create or `patchZone` that carries this object and passes validation runs
/// the computation, even when it re-sends an unchanged source. Under a key each
/// run is recorded against the key's organization as an `isochrones`
/// computation on the `studio-embedded` data usage surface: `requests` for
/// every run, and `polygons` when it succeeds. It is recorded so the
/// organization can see it and is never counted: not toward the Data API's
/// per-minute limit, not toward its monthly allowance, and not among the
/// requests its subscription invoices. The writes that run it are limited on
/// their own, as this document's introduction lists. An origin no way of the
/// activity lies near, placed as a waypoint of the activity is, on the ways it
/// routes on, is refused with a `400` that names the isochrone input rather
/// than a `source` path, `locations` and the origin's index, `0`, and so is an
/// activity that has no routing, `activity`. Any other failure of the
/// computation is a `500`, recorded as a failed `requests` with no `polygons`:
/// the routing engine failing or refusing a request within these checks, a
/// limit of its own included, and a polygon it answers malformed.
final class ZoneSource {
  /// Creates a `ZoneSource` from the properties it is given.
  const ZoneSource({
    required this.kind,
    required this.activity,
    required this.location,
    required this.range_type,
    required this.range,
    this.speed,
    this.ranges,
    this.context,
  });

  /// The generative engine that produced the zone. `isochrones` computes a
  /// reachability polygon for an activity from a single origin point.
  final ZoneSourceKind kind;

  /// The outdoor activity whose routing profile the reachability polygon is
  /// computed for (e.g. `hiking-and-trail`, `road-cycling`).
  final ActivitySlug activity;

  /// Origin point the isochrone is measured from, as a `[longitude, latitude]`
  /// WGS84 coordinate pair. Longitude is bounded to -180..180 and latitude to
  /// -90..90, the same bounds every other coordinate in this contract carries.
  /// The declared bounds are the wider of the two, since one `items` schema
  /// covers both positions; the per-axis rule above is the one enforced.
  final core.List<core.double> location;

  /// Whether `range` is measured as travel time (seconds) or travel distance
  /// (meters).
  final RangeType range_type;

  /// This zone's band value: seconds when `range_type` is `time`, meters when
  /// `range_type` is `distance`. This single band drives the zone's polygon. At
  /// least 1, and at most 7,200 seconds for a `time` band and 25,000 meters for
  /// a `distance` band, the ceilings the Data API's `isochrones` holds a range
  /// to, since a sourced zone's polygon is the isochrone of its source;
  /// anything else is a `400` naming `range`.
  final core.double range;

  /// Travel speed in km/h, overriding the activity's default pace. Accepted
  /// only when `range_type` is `time`, and a 400 beside `distance`: the
  /// reachable area at a given travel time is the one the stated pace covers,
  /// so a slower walker reaches less ground in the same hour. Omit to let the
  /// activity's own pace resolve at compute time, which is what a zone created
  /// without a stated pace stores. Between 0.5 and 100 km/h.
  final core.double? speed;

  /// The full set of band values this zone was created alongside, when it is
  /// one of several coverage bands. Informational: only `range` drives this
  /// zone's polygon, but `range` must be one of these values when present. A
  /// zone authored one band at a time carries no set and omits this. At most
  /// six bands, the ceiling a coverage computation is allowed to request; a
  /// longer set is refused with a validation error.
  ///
  /// The ceiling is stated here rather than declared as `maxItems`,
  /// deliberately. The TypeScript generator expands a `maxItems` of 7 or lower
  /// that has no `minItems` beside it into a union of tuples of every length up
  /// to it, so declaring this one would hand every consumer `[] | [number] |
  /// [number, number] | ...` in place of `number[]`, and no ordinary array
  /// operation would type-check against it. A ceiling of 8 or more generates a
  /// plain array and is declared, which is why a waypoint's `properties`
  /// carries `maxItems: 20` and this carries none.
  final core.List<core.double>? ranges;

  /// Free-form provenance context, such as the matrix ranking that justified a
  /// coverage zone. Stored and echoed back verbatim; never interpreted by the
  /// API. At most 32 top-level fields and 4 KiB once serialized, since it is
  /// stored and echoed on every read of the zone.
  final core.Map<core.String, core.Object?>? context;

  /// Reads a `ZoneSource` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static ZoneSource fromJson(core.Object? json) {
    final map = wire.object(json);
    return ZoneSource(
      kind: wire.field(map, 'kind', ZoneSourceKind.fromJson),
      activity: wire.field(map, 'activity', ActivitySlug.fromJson),
      location: wire.field(map, 'location', wire.listOf(wire.number)),
      range_type: wire.field(map, 'range_type', RangeType.fromJson),
      range: wire.field(map, 'range', wire.number),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
      ranges: wire.fieldOrNull(map, 'ranges', wire.listOf(wire.number)),
      context: wire.fieldOrNull(map, 'context', wire.mapOf(wire.any)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'kind': kind,
    'activity': activity,
    'location': location,
    'range_type': range_type,
    'range': range,
    'speed': ?speed,
    'ranges': ?ranges,
    'context': ?context,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ZoneSource &&
          other.kind == kind &&
          other.activity == activity &&
          wire.same(other.location, location) &&
          other.range_type == range_type &&
          other.range == range &&
          other.speed == speed &&
          wire.same(other.ranges, ranges) &&
          wire.same(other.context, context));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    kind,
    activity,
    wire.hashOf(location),
    range_type,
    range,
    speed,
    wire.hashOf(ranges),
    wire.hashOf(context),
  ]);
}
