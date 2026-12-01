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

/// How a custom waypoint property's `value` should be rendered. The value is
/// always carried as a string on the wire; this tells a renderer how to
/// interpret and format it, so it never has to guess from the content. Null is
/// equivalent to `text`.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const WaypointPropertyFormat(core.String value)
    implements core.String {
  /// Plain text, rendered verbatim.
  static const WaypointPropertyFormat text = WaypointPropertyFormat('text');

  /// A number, rendered with the reader's locale grouping and decimal
  /// separator.
  static const WaypointPropertyFormat number = WaypointPropertyFormat('number');

  /// A duration in seconds, zero or more, rendered as hours and minutes.
  static const WaypointPropertyFormat duration = WaypointPropertyFormat(
    'duration',
  );

  /// A distance in meters, zero or more, rendered in the reader's length unit.
  static const WaypointPropertyFormat distance = WaypointPropertyFormat(
    'distance',
  );

  /// An absolute URL, rendered as a link.
  static const WaypointPropertyFormat url = WaypointPropertyFormat('url');

  /// An RFC 3339 date-time, or a bare YYYY-MM-DD date, rendered in the reader's
  /// locale.
  static const WaypointPropertyFormat date = WaypointPropertyFormat('date');

  /// Reads a `WaypointPropertyFormat` from its wire value, which may be one
  /// this build has never seen.
  static WaypointPropertyFormat fromJson(core.Object? json) =>
      WaypointPropertyFormat(wire.string(json));
}
