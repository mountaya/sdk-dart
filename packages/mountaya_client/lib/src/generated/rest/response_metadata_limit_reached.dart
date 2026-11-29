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
import 'limit_key.dart';

/// Which ceiling a refusal coded `LIMIT_REACHED` met, at `extensions.metadata`
/// of its `429`, with the figures it was read against, so a client can say what
/// is full without a second read. That `429` carries no `Retry-After`: no wait
/// lifts a ceiling.
final class ResponseMetadataLimitReached {
  /// Creates a `ResponseMetadataLimitReached` from the properties it is given.
  const ResponseMetadataLimitReached({
    required this.limit,
    required this.allowed,
    required this.used,
  });

  /// The ceiling that refused the write.
  final LimitKey limit;

  /// How many the ceiling allows.
  final core.int allowed;

  /// How many are held now, the count the write would have taken past
  /// `allowed`.
  final core.int used;

  /// Reads a `ResponseMetadataLimitReached` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static ResponseMetadataLimitReached fromJson(core.Object? json) {
    final map = wire.object(json);
    return ResponseMetadataLimitReached(
      limit: wire.field(map, 'limit', LimitKey.fromJson),
      allowed: wire.field(map, 'allowed', wire.integer),
      used: wire.field(map, 'used', wire.integer),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'limit': limit,
    'allowed': allowed,
    'used': used,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is ResponseMetadataLimitReached &&
          other.limit == limit &&
          other.allowed == allowed &&
          other.used == used);

  @core.override
  core.int get hashCode => core.Object.hashAll([limit, allowed, used]);
}
