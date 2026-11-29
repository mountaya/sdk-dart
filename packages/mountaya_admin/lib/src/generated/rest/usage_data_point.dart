// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'usage_client_name.dart';
import 'usage_data_resource_type.dart';
import 'usage_data_surface.dart';
import 'usage_metric.dart';
import 'usage_status_class.dart';

/// One day's data usage, for one operation, on one surface, from one SDK at one
/// version, on one metric, in one status class. A day on which an operation
/// both succeeded and failed yields one point per class rather than one total,
/// so availability is read from the same payload as the volume that counts,
/// which is the `requests` figures of class `2xx` alone, one per root field
/// answered without an error, what a monthly allowance counts and what a
/// self-serve organization is invoiced for (the per-minute limit counts HTTP
/// requests instead): every other metric measures work inside a request and is
/// reported, not counted. A failed request records `requests` alone: the other
/// metrics count work that did not happen. Only the `api` and `mcp` surfaces
/// count, whichever SDK they name; `studio-online` and `studio-embedded` are
/// reported and never counted.
final class UsageDataPoint {
  /// Creates a `UsageDataPoint` from the properties it is given.
  const UsageDataPoint({
    required this.date,
    required this.resource_type,
    required this.surface,
    required this.client_name,
    required this.client_version,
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

  /// The SDK the requests named themselves as, in their `X-Mountaya-Client`
  /// header. It is reported as they sent it and never decides what counts.
  final UsageClientName client_name;

  /// The version of that SDK the requests named: one of the ten highest
  /// versions of it that carry a figure in the point's series over the
  /// requested window, a series being the points that differ from this one only
  /// by day, SDK, version and figure, or `older` for every lower version of it
  /// in that series, summed into one figure. `null` when the requests named no
  /// version in the form `MAJOR.MINOR.PATCH`, when they were refused before
  /// their operation ran (a `402`, a `403`, a `429`, or a `500` while their
  /// credential was checked), and always when `client_name` is `unknown`. A day
  /// records a bounded number of versions of an SDK for an organization: every
  /// one when its requests name at most 32 that UTC day, and past that a
  /// version named later in the day may be reported as `null`.
  final core.String? client_version;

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
      client_name: wire.field(map, 'client_name', UsageClientName.fromJson),
      client_version: wire.fieldOrNull(map, 'client_version', wire.string),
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
    'client_name': client_name,
    'client_version': client_version,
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
          other.client_name == client_name &&
          other.client_version == client_version &&
          other.metric == metric &&
          other.status_class == status_class &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    date,
    resource_type,
    surface,
    client_name,
    client_version,
    metric,
    status_class,
    value,
  ]);
}
