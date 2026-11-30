// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'webhook_health_window.dart';

/// The query of `getOrganizationWebhookHealth`, one property to a parameter.
final class GetOrganizationWebhookHealthQuery {
  /// Creates the query from the parameters it is given.
  const GetOrganizationWebhookHealthQuery({
    this.webhook_endpoint_id,
    this.window,
    this.start_at,
    this.end_at,
  });

  /// Keep only what concerns this webhook endpoint of the organization: one it
  /// holds, or one it deleted, whose deliveries stay readable for the 13 months
  /// they are kept. One that names no endpoint the organization held in those
  /// 13 months is a `400` naming it. Omitted, every destination is covered, the
  /// notification emails included.
  final core.String? webhook_endpoint_id;

  /// The window to report on, ending at the hour the request is answered in.
  /// Omitted with no range, it is `24h`; beside `start_at` or `end_at` it is a
  /// `400`.
  final WebhookHealthWindow? window;

  /// The first instant covered, inclusive, as an RFC 3339 date-time. Events and
  /// deliveries are kept 13 months, so an instant before that covers nothing
  /// more. A `start_at` after `end_at` is a `400` naming both.
  final core.DateTime? start_at;

  /// The instant the range ends at, exclusive, as an RFC 3339 date-time.
  /// Omitted, the range runs to the moment the request is answered.
  final core.DateTime? end_at;

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'webhook_endpoint_id': ?webhook_endpoint_id,
    'window': ?window,
    'start_at': ?wire.orNull(start_at, wire.writeDateTime),
    'end_at': ?wire.orNull(end_at, wire.writeDateTime),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetOrganizationWebhookHealthQuery &&
          other.webhook_endpoint_id == webhook_endpoint_id &&
          other.window == window &&
          other.start_at == start_at &&
          other.end_at == end_at);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([webhook_endpoint_id, window, start_at, end_at]);
}
