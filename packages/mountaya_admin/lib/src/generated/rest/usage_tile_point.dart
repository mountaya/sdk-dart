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

import 'usage_status_class.dart';
import 'usage_tile_resource_type.dart';
import 'usage_tile_surface.dart';

/// One day's Tile API usage, for one kind of resource, from one surface, in one
/// status class. A day on which a resource was served from both the embed and
/// the API, or both succeeded and failed, yields one point per combination
/// rather than one total: a client that wants the combined figure adds them,
/// and a client that wants what the monthly allowance counts reads the `2xx`
/// points of the `api` and `embedding` surfaces, the only ones counted.
final class UsageTilePoint {
  /// Creates a `UsageTilePoint` from the properties it is given.
  const UsageTilePoint({
    required this.date,
    required this.resource_type,
    required this.surface,
    required this.status_class,
    required this.requests,
  });

  /// The day the figure covers, as a UTC calendar day.
  final core.String date;

  /// What the requests asked for.
  final UsageTileResourceType resource_type;

  /// Where the requests came from.
  final UsageTileSurface surface;

  /// How the requests ended, so availability is read from the same payload as
  /// the volume the monthly allowance counts.
  final UsageStatusClass status_class;

  /// How many requests this combination covers.
  final core.int requests;

  /// Reads a `UsageTilePoint` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static UsageTilePoint fromJson(core.Object? json) {
    final map = wire.object(json);
    return UsageTilePoint(
      date: wire.field(map, 'date', wire.string),
      resource_type: wire.field(
        map,
        'resource_type',
        UsageTileResourceType.fromJson,
      ),
      surface: wire.field(map, 'surface', UsageTileSurface.fromJson),
      status_class: wire.field(map, 'status_class', UsageStatusClass.fromJson),
      requests: wire.field(map, 'requests', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'date': date,
    'resource_type': resource_type,
    'surface': surface,
    'status_class': status_class,
    'requests': requests,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is UsageTilePoint &&
          other.date == date &&
          other.resource_type == resource_type &&
          other.surface == surface &&
          other.status_class == status_class &&
          other.requests == requests);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    date,
    resource_type,
    surface,
    status_class,
    requests,
  ]);
}
