// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'read_surface.dart';

/// The query of `getItineraryPace`, one property to a parameter.
final class GetItineraryPaceQuery {
  /// Creates the query from the parameters it is given.
  const GetItineraryPaceQuery({required this.speed, this.surface});

  /// Travel speed in km/h on LEVEL ground: the flat pace the travel-time model
  /// starts from, the same quantity `ItinerarySegment.speed` carries and never
  /// the resolved per-stretch speed `speed_info` reports. Required: there is no
  /// default, because the itinerary already has one and a caller who did not
  /// name a pace should read that instead.
  ///
  /// km/h regardless of what the caller displays. Units are a display
  /// preference and the wire carries one unit, so a client showing mph, min/km
  /// or min/mi converts before sending. Outside 0.5 and 100 the value is
  /// REJECTED rather than clamped: a pace nobody walks is a mistake worth
  /// reporting, not one worth guessing at.
  final core.double speed;

  /// Reads the published snapshot rather than the draft. `published` is the
  /// only accepted value: there is deliberately no `draft` spelling, because
  /// the param only ever narrows what the caller is served. An unrecognized
  /// value is rejected with a validation error rather than silently ignored. A
  /// read of one itinerary, or of one zone, refuses it with `403` when it is
  /// personal, owned by no organization, to the person whose it is: the
  /// published surface is what a video and an embed are made of, and a personal
  /// itinerary or zone makes neither. Every other caller reads a personal
  /// itinerary or zone as published, and since one is never published it is
  /// answered as one that does not exist.
  final ReadSurface? surface;

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'speed': speed,
    'surface': ?surface,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetItineraryPaceQuery &&
          other.speed == speed &&
          other.surface == surface);

  @core.override
  core.int get hashCode => core.Object.hashAll([speed, surface]);
}
