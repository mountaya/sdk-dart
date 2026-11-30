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

import '../wire.dart' as wire;

/// File type of a time-series export, the distinction FIT and TCX draw
/// natively. `course` encodes a planned route a device can navigate turn by
/// turn; `activity` encodes the same geometry as a completed workout, with
/// timestamps synthesized from each segment's planned start and estimated
/// duration. The timeline only moves forward: a segment's planned start is used
/// when it comes after the previous segment's end; otherwise the segment starts
/// one second after it. Applies to the `fit` and `tcx` export formats only, and
/// defaults to `course` when omitted.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ExportVariant(core.String value) implements core.String {
  /// A planned route a device can navigate turn by turn. The default when no
  /// variant is named.
  static const ExportVariant course = ExportVariant('course');

  /// The same geometry as a completed workout, with timestamps synthesized from
  /// each segment's planned start and estimated duration. The timeline only
  /// moves forward: a segment's planned start is used when it comes after the
  /// previous segment's end; otherwise the segment starts one second after it.
  static const ExportVariant activity = ExportVariant('activity');

  /// Reads an `ExportVariant` from its wire value, which may be one this build
  /// has never seen.
  static ExportVariant fromJson(core.Object? json) =>
      ExportVariant(wire.string(json));
}
