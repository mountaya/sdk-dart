// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;

/// A file-level observation an import preview reports without refusing the
/// file.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ImportWarning(core.String value) implements core.String {
  /// A track in the file carried nothing usable once cleaned, and was skipped.
  static const ImportWarning trackEmpty = ImportWarning('track-empty');

  /// The file carried more than 5,000 waypoints, the most `postItineraryImport`
  /// persists in one request, so the preview proposes the first 5,000 in the
  /// order the file gives them and leaves the rest out. Reported once, whatever
  /// the number left out.
  static const ImportWarning waypointsTruncated = ImportWarning(
    'waypoints-truncated',
  );

  /// Reads an `ImportWarning` from its wire value, which may be one this build
  /// has never seen.
  static ImportWarning fromJson(core.Object? json) =>
      ImportWarning(wire.string(json));
}
