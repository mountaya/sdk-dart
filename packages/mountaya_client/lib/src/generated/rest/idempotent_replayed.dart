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

import '../wire.dart' as wire;

/// The value of the `Idempotent-Replayed` response header: `true` on an answer
/// replayed from an earlier request carrying the same `Idempotency-Key`.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const IdempotentReplayed(core.String value)
    implements core.String {
  /// The answer is the stored answer to an earlier request with the same key.
  static const IdempotentReplayed true_ = IdempotentReplayed('true');

  /// Reads an `IdempotentReplayed` from its wire value, which may be one this
  /// build has never seen.
  static IdempotentReplayed fromJson(core.Object? json) =>
      IdempotentReplayed(wire.string(json));
}
