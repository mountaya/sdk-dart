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

import 'webhook_health_destination.dart';
import 'webhook_health_figures.dart';
import 'webhook_health_granularity.dart';
import 'webhook_health_point.dart';

/// The reliability of an organization's webhooks over a span of time:
/// Mountaya's service availability apart from each endpoint's success, as
/// totals, as a series of hours or days, and one line per destination. It
/// covers the organization's endpoints and its notification emails, or one
/// endpoint.
final class WebhookHealth {
  /// Creates a `WebhookHealth` from the properties it is given.
  const WebhookHealth({
    this.webhook_endpoint_id,
    required this.start_at,
    required this.end_at,
    required this.granularity,
    required this.totals,
    required this.series,
    required this.destinations,
  });

  /// The endpoint the report is narrowed to, when it is.
  final core.String? webhook_endpoint_id;

  /// The first instant the report covers, inclusive.
  final core.DateTime start_at;

  /// The instant the report ends at, exclusive.
  final core.DateTime end_at;

  /// How long each point of `series` covers.
  final WebhookHealthGranularity granularity;

  /// The figures of the whole span.
  final WebhookHealthFigures totals;

  /// The figures of each hour or day of the span, oldest first, every one of
  /// them present, an empty one with zero counts and null rates.
  final core.List<WebhookHealthPoint> series;

  /// One line per destination: each endpoint of the organization, or the one
  /// endpoint the report is narrowed to, and the notification emails, on a
  /// report that is not narrowed.
  final core.List<WebhookHealthDestination> destinations;

  /// Reads a `WebhookHealth` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WebhookHealth fromJson(core.Object? json) {
    final map = wire.object(json);
    return WebhookHealth(
      webhook_endpoint_id: wire.fieldOrNull(
        map,
        'webhook_endpoint_id',
        wire.string,
      ),
      start_at: wire.field(map, 'start_at', wire.dateTime),
      end_at: wire.field(map, 'end_at', wire.dateTime),
      granularity: wire.field(
        map,
        'granularity',
        WebhookHealthGranularity.fromJson,
      ),
      totals: wire.field(map, 'totals', WebhookHealthFigures.fromJson),
      series: wire.field(
        map,
        'series',
        wire.listOf(WebhookHealthPoint.fromJson),
      ),
      destinations: wire.field(
        map,
        'destinations',
        wire.listOf(WebhookHealthDestination.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'webhook_endpoint_id': ?webhook_endpoint_id,
    'start_at': wire.writeDateTime(start_at),
    'end_at': wire.writeDateTime(end_at),
    'granularity': granularity,
    'totals': totals.toJson(),
    'series': [for (final e0 in series) e0.toJson()],
    'destinations': [for (final e0 in destinations) e0.toJson()],
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WebhookHealth &&
          other.webhook_endpoint_id == webhook_endpoint_id &&
          other.start_at == start_at &&
          other.end_at == end_at &&
          other.granularity == granularity &&
          other.totals == totals &&
          wire.same(other.series, series) &&
          wire.same(other.destinations, destinations));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    webhook_endpoint_id,
    start_at,
    end_at,
    granularity,
    totals,
    wire.hashOf(series),
    wire.hashOf(destinations),
  ]);
}
