// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'read_surface.dart';

/// The query of `getItinerary`, one property to a parameter.
final class GetItineraryQuery {
  /// Creates the query from the parameters it is given.
  const GetItineraryQuery({this.surface});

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
  core.Map<core.String, core.Object?> toJson() => {'surface': ?surface};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is GetItineraryQuery && other.surface == surface);

  @core.override
  core.int get hashCode => core.Object.hashAll([surface]);
}
