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

/// A route a map renderer fetches on its own, which no method binds.
library;

import 'dart:core' as core;

/// A route a map renderer fetches on its own: a tile, or the base map's style, TileJSON, sprite and
/// glyph documents (SPEC.md section 3).
///
/// The renderer reads it, never a caller who awaits it.
final class UrlTemplate {
  /// A route as the contract states it.
  const UrlTemplate({
    required this.operationId,
    required this.path,
    this.pathParameters = const [],
    this.queryParameters = const [],
    this.mediaTypes = const [],
  });

  /// The contract's `operationId` for the route.
  final core.String operationId;

  /// The path template, each parameter in braces, resolved against its surface's origin.
  final core.String path;

  /// The path's parameters, in the order the path names them.
  final core.List<core.String> pathParameters;

  /// The query parameters the route takes.
  final core.List<core.String> queryParameters;

  /// The media types the server answers in.
  final core.List<core.String> mediaTypes;

  /// Returns [path] with each placeholder [values] names replaced by its value, encoded as a
  /// path segment, and every other placeholder left as written, as a renderer's `{z}`, `{x}`
  /// and `{y}` are.
  core.String filled(core.Map<core.String, core.String> values) {
    var text = path;
    for (final core.MapEntry(:key, :value) in values.entries) {
      text = text.replaceAll('{$key}', core.Uri.encodeComponent(value));
    }
    return text;
  }
}
