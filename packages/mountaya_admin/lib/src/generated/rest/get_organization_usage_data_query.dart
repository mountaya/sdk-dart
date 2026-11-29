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

import 'usage_data_resource_type.dart';
import 'usage_data_surface.dart';
import 'usage_metric.dart';

/// The query of `getOrganizationUsageData`, one property to a parameter.
final class GetOrganizationUsageDataQuery {
  /// Creates the query from the parameters it is given.
  const GetOrganizationUsageDataQuery({
    this.start_at,
    this.end_at,
    this.used_publishable_key,
    this.resource_type,
    this.metric,
    this.surface,
  });

  /// First day to report, inclusive, as a UTC calendar day. Omitted together
  /// with `end_at`, the range is the current month plus the three complete
  /// months before it. Sent alone, the range runs from it to the end of the
  /// current month, or to the day 365 days after it when that comes first. Sent
  /// alone, a `start_at` after the last day of the current month opens no range
  /// and is a `400` with one entry, at `start_at`. A range is at most 366
  /// calendar days, both ends included, so `end_at` is at most 365 days after
  /// `start_at`. A `start_at` after `end_at` is a `400`, and so is a wider
  /// range, with one entry at `start_at` and one at `end_at`.
  final core.String? start_at;

  /// Last day to report, inclusive, as a UTC calendar day. Sent alone, the
  /// range starts on the day 365 days before it, so it spans 366 calendar days,
  /// the most a range may. A wider range, an `end_at` more than 365 days after
  /// `start_at`, is a `400` with one entry at `start_at` and one at `end_at`.
  final core.String? end_at;

  /// Report only the usage that arrived on one publishable key, named by its
  /// `pk_` value. It is spelled `used_publishable_key` rather than
  /// `publishable_key` because the shorter name is how a credential is
  /// presented on a query string, and a filter that collided with it would
  /// change who the request is authenticated as. The `studio-online` and
  /// `share` figures are drawn by pages of Mountaya's web application, under a
  /// key of its own rather than one of the organization's, so a filter on one
  /// of the organization's keys leaves them out.
  final core.String? used_publishable_key;

  /// Report only one Data API operation. Combined with `metric`, the pair must
  /// be one that exists; an impossible pair is a 400.
  final UsageDataResourceType? resource_type;

  /// Report only one metric. Combined with `resource_type`, the pair must be
  /// one that exists: `polygons` belongs to `isochrones` and nothing else, so
  /// asking for it beside `directions` is a 400.
  final UsageMetric? metric;

  /// Report only one surface. Omitted, all four are reported. Only `api` and
  /// `mcp` count toward the per-minute limit, the monthly allowance and the
  /// invoice; `studio-online` and `studio-embedded` are the work Map Studio in
  /// Mountaya's web application and an Embedded Studio did, reported and never
  /// counted.
  final UsageDataSurface? surface;

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'start_at': ?start_at,
    'end_at': ?end_at,
    'used_publishable_key': ?used_publishable_key,
    'resource_type': ?resource_type,
    'metric': ?metric,
    'surface': ?surface,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetOrganizationUsageDataQuery &&
          other.start_at == start_at &&
          other.end_at == end_at &&
          other.used_publishable_key == used_publishable_key &&
          other.resource_type == resource_type &&
          other.metric == metric &&
          other.surface == surface);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    start_at,
    end_at,
    used_publishable_key,
    resource_type,
    metric,
    surface,
  ]);
}
