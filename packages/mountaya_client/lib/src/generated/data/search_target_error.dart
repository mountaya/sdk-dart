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
import 'error_code.dart';
import 'search_target.dart';

/// Single graceful-degradation entry. Emitted in SearchResult.errors when a
/// per-target branch fails.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class SearchTargetError {
  /// Creates a `SearchTargetError` from the properties it is given.
  const SearchTargetError({this.target, this.code, this.message});

  /// Identifier of the target whose branch failed.
  final SearchTarget? target;

  /// Why this target's branch failed. The same `extensions.code` that querying
  /// this target on its own would have emitted on the spec `errors[]` array.
  final ErrorCode? code;

  /// Message describing the failure, localized by the Accept-Language header.
  final core.String? message;

  /// Reads a `SearchTargetError` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SearchTargetError fromJson(core.Object? json) {
    final map = wire.object(json);
    return SearchTargetError(
      target: wire.fieldOrNull(map, 'target', SearchTarget.fromJson),
      code: wire.fieldOrNull(map, 'code', ErrorCode.fromJson),
      message: wire.fieldOrNull(map, 'message', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'target': ?target,
    'code': ?code,
    'message': ?message,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SearchTargetError &&
          other.target == target &&
          other.code == code &&
          other.message == message);

  @core.override
  core.int get hashCode => core.Object.hashAll([target, code, message]);
}
