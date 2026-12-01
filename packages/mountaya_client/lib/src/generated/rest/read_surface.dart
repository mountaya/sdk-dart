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

import '../wire.dart' as wire;

/// Which snapshot of a resource to read. `published` is the only accepted
/// value: there is deliberately no `draft` spelling, because the parameter only
/// ever narrows what the caller is served, and omitting it already means
/// "whatever I am authorized to see". An unrecognized value is rejected with a
/// validation error rather than silently ignored.
///
/// Declared once and shared, because the same single-value vocabulary is
/// accepted by the itinerary and zone reads on the Map Studio API and by the
/// itinerary, zone and collection tiles and the collection's specification on
/// the Tile API. A second value added here has to mean the same thing on both.
///
/// It is one of two vocabularies spelled `surface` on this contract, and the
/// one about CONTENT. `UsageTileSurface` names where a counted request came
/// from, decided by the server after the fact. This one names which snapshot a
/// single read returns, and is decided by the caller on every request.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ReadSurface(core.String value) implements core.String {
  /// Read the published snapshot, never the draft.
  static const ReadSurface published = ReadSurface('published');

  /// Reads a `ReadSurface` from its wire value, which may be one this build has
  /// never seen.
  static ReadSurface fromJson(core.Object? json) =>
      ReadSurface(wire.string(json));
}
