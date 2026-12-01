// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// How an itinerary came to be.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ItineraryOrigin(core.String value) implements core.String {
  /// Created empty, with `postItinerary`.
  static const ItineraryOrigin created = ItineraryOrigin('created');

  /// Created from a file, with `postItineraryImport`.
  static const ItineraryOrigin imported = ItineraryOrigin('imported');

  /// Copied from another itinerary, with `postItineraryDuplicate`.
  static const ItineraryOrigin duplicated = ItineraryOrigin('duplicated');

  /// Reads an `ItineraryOrigin` from its wire value, which may be one this
  /// build has never seen.
  static ItineraryOrigin fromJson(core.Object? json) =>
      ItineraryOrigin(wire.string(json));
}
