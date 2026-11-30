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

/// The query of `getCollectionSpecification`, one property to a parameter.
final class GetCollectionSpecificationQuery {
  /// Creates the query from the parameters it is given.
  const GetCollectionSpecificationQuery({
    this.surface,
    this.with_zones,
    this.with_itineraries,
  });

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

  /// Whether the collection's zones are part of the answer. On this route that
  /// is the zone layers the specification declares.
  ///
  /// It declares no `default`, and that is deliberate rather than an omission:
  /// the value when the parameter is absent is the organization's own default
  /// for this layer, clamped to its safety rules for a publishable-key caller,
  /// so there is no one figure this document could publish. For a request from
  /// Mountaya's web application, which names no organization of its own, that
  /// organization is Mountaya's own, and its default is not clamped. Sending it
  /// explicitly is the way to decide it per request, within the rule: on a
  /// publishable-key request an explicit `true` is still capped by the
  /// organization's safety rule.
  final core.bool? with_zones;

  /// Whether the collection's itineraries are part of the answer. On this route
  /// that is the itinerary layers the specification declares, `itinerary_lines`
  /// and `itinerary_points`.
  ///
  /// It declares no `default`, and that is deliberate rather than an omission:
  /// the value when the parameter is absent is the organization's own default
  /// for this layer, clamped to its safety rules for a publishable-key caller,
  /// so there is no one figure this document could publish. For a request from
  /// Mountaya's web application, which names no organization of its own, that
  /// organization is Mountaya's own, and its default is not clamped. Sending it
  /// explicitly is the way to decide it per request, within the rule: on a
  /// publishable-key request an explicit `true` is still capped by the
  /// organization's safety rule.
  final core.bool? with_itineraries;

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {
    'surface': ?surface,
    'with_zones': ?with_zones,
    'with_itineraries': ?with_itineraries,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetCollectionSpecificationQuery &&
          other.surface == surface &&
          other.with_zones == with_zones &&
          other.with_itineraries == with_itineraries);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([surface, with_zones, with_itineraries]);
}
