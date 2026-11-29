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
import 'usage_status_class.dart';
import 'usage_tile_resource_type.dart';
import 'usage_tile_surface.dart';

/// One day's Tile API usage, for one kind of resource, from one surface, from
/// one SDK at one version, in one status class. A day on which a resource was
/// served from both the embed and the API, or both succeeded and failed, yields
/// one point per combination rather than one total: a client that wants the
/// combined figure adds them, and a client that wants what the monthly
/// allowance counts reads the `2xx` points of the `api` and `embedding`
/// surfaces, the only ones counted, whichever SDK they name, `terrain` aside,
/// which is never counted on any surface.
final class UsageTilePoint {
  /// Creates a `UsageTilePoint` from the properties it is given.
  const UsageTilePoint({
    required this.date,
    required this.resource_type,
    required this.surface,
    required this.client_name,
    required this.client_version,
    required this.status_class,
    required this.requests,
  });

  /// The day the figure covers, as a UTC calendar day.
  final core.String date;

  /// What the requests asked for.
  final UsageTileResourceType resource_type;

  /// Where the requests came from.
  final UsageTileSurface surface;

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
      client_name: wire.field(map, 'client_name', UsageClientName.fromJson),
      client_version: wire.fieldOrNull(map, 'client_version', wire.string),
      status_class: wire.field(map, 'status_class', UsageStatusClass.fromJson),
      requests: wire.field(map, 'requests', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'date': date,
    'resource_type': resource_type,
    'surface': surface,
    'client_name': client_name,
    'client_version': client_version,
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
          other.client_name == client_name &&
          other.client_version == client_version &&
          other.status_class == status_class &&
          other.requests == requests);

  @core.override
  core.int get hashCode => core.Object.hashAll([
    date,
    resource_type,
    surface,
    client_name,
    client_version,
    status_class,
    requests,
  ]);
}
