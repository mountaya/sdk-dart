// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.9.0, model digest
// f9ded6dd4ca71cb8f89c6974c42adec77509ee9a19e5afd01c31b6ea9dcc33ea.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'usage_data_resource_type.dart';
import 'usage_data_surface.dart';
import 'usage_metric.dart';
import 'usage_status_class.dart';

/// One day's data usage, for one operation, on one surface, on one metric, in
/// one status class. A day on which an operation both succeeded and failed
/// yields one point per class rather than one total, so availability is read
/// from the same payload as the volume that counts, which is the `requests`
/// figures of class `2xx` alone, one per root field answered without an error,
/// what a monthly allowance counts and what a self-serve organization is
/// invoiced for (the per-minute limit counts HTTP requests instead): every
/// other metric measures work inside a request and is reported, not counted. A
/// failed request records `requests` alone: the other metrics count work that
/// did not happen. Only the `api` and `mcp` surfaces count; `studio-online` and
/// `studio-embedded` are reported and never counted.
final class UsageDataPoint {
  /// Creates a `UsageDataPoint` from the properties it is given.
  const UsageDataPoint({
    required this.date,
    required this.resource_type,
    required this.surface,
    required this.metric,
    required this.status_class,
    required this.value,
  });

  /// The day the figure covers, as a UTC calendar day.
  final core.String date;

  /// Which Data API operation the figure belongs to.
  final UsageDataResourceType resource_type;

  /// Where the usage was made: a Data API request from one of the
  /// organization's own clients, a request through Mountaya's MCP server, or
  /// the work Map Studio in Mountaya's web application or an Embedded Studio
  /// did, which is reported and never counted.
  final UsageDataSurface surface;

  /// What this figure counts, which decides how to read `value`.
  final UsageMetric metric;

  /// How the requests ended, so availability is read from the same payload as
  /// the volume that counts.
  final UsageStatusClass status_class;

  /// How much of the metric this combination covers.
  final core.int value;

  /// Reads a `UsageDataPoint` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static UsageDataPoint fromJson(core.Object? json) {
    final map = wire.object(json);
    return UsageDataPoint(
      date: wire.field(map, 'date', wire.string),
      resource_type: wire.field(
        map,
        'resource_type',
        UsageDataResourceType.fromJson,
      ),
      surface: wire.field(map, 'surface', UsageDataSurface.fromJson),
      metric: wire.field(map, 'metric', UsageMetric.fromJson),
      status_class: wire.field(map, 'status_class', UsageStatusClass.fromJson),
      value: wire.field(map, 'value', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'date': date,
    'resource_type': resource_type,
    'surface': surface,
    'metric': metric,
    'status_class': status_class,
    'value': value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is UsageDataPoint &&
          other.date == date &&
          other.resource_type == resource_type &&
          other.surface == surface &&
          other.metric == metric &&
          other.status_class == status_class &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    date,
    resource_type,
    surface,
    metric,
    status_class,
    value,
  ]);
}
