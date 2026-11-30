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

/// The page a listing served, reported at `extensions.metadata.pagination` on
/// every listing that pages. A listing pages by cursor: the next page is asked
/// for with `next_cursor`, and the last page reports none.
final class PaginationMetadata {
  /// Creates a `PaginationMetadata` from the properties it is given.
  const PaginationMetadata({required this.limit, required this.next_cursor});

  /// The page size the listing was served at: the `limit` sent, or 50 when none
  /// was.
  final core.int limit;

  /// The `cursor` that asks for the page after this one, with the same filters
  /// and `sort`, or null when this page is the last. A page that is not the
  /// last may hold fewer than `limit` items; the end is told by this field
  /// alone.
  final core.String? next_cursor;

  /// Reads a `PaginationMetadata` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static PaginationMetadata fromJson(core.Object? json) {
    final map = wire.object(json);
    return PaginationMetadata(
      limit: wire.field(map, 'limit', wire.integer),
      next_cursor: wire.fieldOrNull(map, 'next_cursor', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'limit': limit,
    'next_cursor': next_cursor,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PaginationMetadata &&
          other.limit == limit &&
          other.next_cursor == next_cursor);

  @core.override
  core.int get hashCode => core.Object.hashAll([limit, next_cursor]);
}
