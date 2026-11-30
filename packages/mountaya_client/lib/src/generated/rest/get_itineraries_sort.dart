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

/// A set of values the contract writes inline, which it names
/// `GetItinerariesSort`.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const GetItinerariesSort(core.String value)
    implements core.String {
  /// `-updated_at`, as the wire spells it.
  static const GetItinerariesSort updatedAtDescending = GetItinerariesSort(
    '-updated_at',
  );

  /// `updated_at`, as the wire spells it.
  static const GetItinerariesSort updatedAt = GetItinerariesSort('updated_at');

  /// `-created_at`, as the wire spells it.
  static const GetItinerariesSort createdAtDescending = GetItinerariesSort(
    '-created_at',
  );

  /// `created_at`, as the wire spells it.
  static const GetItinerariesSort createdAt = GetItinerariesSort('created_at');

  /// `name`, as the wire spells it.
  static const GetItinerariesSort name = GetItinerariesSort('name');

  /// `-name`, as the wire spells it.
  static const GetItinerariesSort nameDescending = GetItinerariesSort('-name');

  /// Reads a `GetItinerariesSort` from its wire value, which may be one this
  /// build has never seen.
  static GetItinerariesSort fromJson(core.Object? json) =>
      GetItinerariesSort(wire.string(json));
}
