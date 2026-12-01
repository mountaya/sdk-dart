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
import 'pagination_metadata.dart';

/// The `extensions.metadata` object every listing that pages returns. It
/// carries the page and nothing else, so `extensions.metadata.pagination` is
/// the one path a client reads paging from. A listing that does not page, a
/// catalog or a usage series, answers with no `extensions` at all.
final class ListMetadata {
  /// Creates a `ListMetadata` from the properties it is given.
  const ListMetadata({required this.pagination});

  /// The page this listing served, and the cursor of the next one.
  final PaginationMetadata pagination;

  /// Reads a `ListMetadata` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static ListMetadata fromJson(core.Object? json) {
    final map = wire.object(json);
    return ListMetadata(
      pagination: wire.field(map, 'pagination', PaginationMetadata.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'pagination': pagination.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ListMetadata && other.pagination == pagination);

  @core.override
  core.int get hashCode => core.Object.hashAll([pagination]);
}
