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

/// Which mutation a collaboration change frame reports. A consumer refetches
/// the resource on a create or an update and drops it on a delete; the frame
/// says what happened, never how.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const CollabChangeAction(core.String value)
    implements core.String {
  /// The resource was created.
  static const CollabChangeAction created = CollabChangeAction('created');

  /// The resource was updated.
  static const CollabChangeAction updated = CollabChangeAction('updated');

  /// The resource was deleted, and the frame is the last one about it.
  static const CollabChangeAction deleted = CollabChangeAction('deleted');

  /// Reads a `CollabChangeAction` from its wire value, which may be one this
  /// build has never seen.
  static CollabChangeAction fromJson(core.Object? json) =>
      CollabChangeAction(wire.string(json));
}
