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

/// Publication state of a zone. Derived server-side from whether the zone has a
/// live publication right now; it is read-only and is never accepted as an
/// input.
///
/// It is open: a value this build has never seen decodes as itself, and the
/// constants below are the values the contract names today. It is an extension
/// type, erased at run time, so `is` cannot tell it from a `String`: compare
/// values.
extension type const ZoneStatus(core.String value) implements core.String {
  /// The zone has no live publication, because it has never been published or
  /// because it was taken down. It is fully editable and readable in the
  /// studio, but the public surfaces (a read of it as published, the tiles
  /// drawn from published content and Mountaya's hosted embed) serve nothing
  /// for it.
  static const ZoneStatus draft = ZoneStatus('draft');

  /// The zone has a live publication. The public surfaces serve that published
  /// snapshot, which is unaffected by any subsequent draft edit until the next
  /// publish.
  static const ZoneStatus published = ZoneStatus('published');

  /// Reads a `ZoneStatus` from its wire value, which may be one this build has
  /// never seen.
  static ZoneStatus fromJson(core.Object? json) =>
      ZoneStatus(wire.string(json));
}
