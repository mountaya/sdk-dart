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

import 'read_surface.dart';

/// The query of `postItineraryDuplicate`, one property to a parameter.
final class PostItineraryDuplicateQuery {
  /// Creates the query from the parameters it is given.
  const PostItineraryDuplicateQuery({this.surface});

  /// Copies from the published snapshot where the credential would otherwise
  /// copy the draft. Without it the source is read as `getItinerary` serves it:
  /// a key with a session token reads its own organization's draft, while a key
  /// alone, and any key reading another organization's itinerary, reads the
  /// last publication. `published` is the only accepted value: there is
  /// deliberately no `draft` spelling, because the param only ever narrows what
  /// the caller is served. An unrecognized value is rejected with a validation
  /// error rather than silently ignored.
  ///
  /// It applies to the SOURCE read only. The copy itself always starts as an
  /// unpublished draft, whichever surface it was taken from. Accepted here for
  /// the same reason getItinerary accepts it: a studio surface that shows the
  /// user the published copy must be able to duplicate what it is showing them,
  /// not the draft behind it.
  final ReadSurface? surface;

  /// The query as the request carries it: one entry to a parameter, and none
  /// for a parameter left `null`.
  core.Map<core.String, core.Object?> toJson() => {'surface': ?surface};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PostItineraryDuplicateQuery && other.surface == surface);

  @core.override
  core.int get hashCode => core.Object.hashAll([surface]);
}
