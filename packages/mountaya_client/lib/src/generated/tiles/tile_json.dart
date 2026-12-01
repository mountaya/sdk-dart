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

/// A tile source described by a TileJSON document
/// (https://github.com/mapbox/tilejson-spec), ready to hand to a map renderer
/// unmodified: where its tiles are fetched from, its zoom range, its bounds and
/// its attribution. Its `tiles` templates point at this API, so a renderer that
/// registers the source reaches its tiles through this API alone, under the
/// credential it sends here, and no address in it carries a credential of
/// Mountaya's.
///
/// The document is the TileJSON format rather than this contract's, so its
/// members are not declared here, and a member that format adds reaches a
/// client unchanged. It declares its own version in its `tilejson` member: the
/// version the base-map provider's document carries, which Mountaya does not
/// set. The elevation source's document also carries the `encoding` its pixels
/// are decoded with.
typedef TileJson = core.Map<core.String, core.Object?>;
