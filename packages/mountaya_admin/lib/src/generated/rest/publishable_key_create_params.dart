// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'publishable_key_scope.dart';

/// A new publishable key. Both fields are required: a key with no scopes
/// reaches nothing, so there is no useful default to fall back on, and an empty
/// `scopes` list is a 400. The key is given exactly the scopes listed: none is
/// added because another is present.
final class PublishableKeyCreateParams {
  /// Creates a `PublishableKeyCreateParams` from the properties it is given.
  const PublishableKeyCreateParams({required this.name, required this.scopes});

  /// Display name of the publishable key: 2 to 30 characters as sent, and still
  /// at least 2 once leading and trailing whitespace is trimmed, which is the
  /// form it is stored in. A name is one line: a tab, a line break or a line
  /// separator between two of its characters is a `400`, and one at either end
  /// is trimmed with the whitespace there.
  final core.String name;

  /// The scopes to give the key, each at most once. A key carries at least one:
  /// an empty list is a `400` naming `scopes`. A scope is granted only while
  /// the organization holds its product, so one it does not hold is a `402`
  /// naming its position in the list. `management` is carried alone: a list
  /// naming it beside another scope is a `400` naming the position of each
  /// scope beside it. `studio-embedded` is carried with `tiles` and `data`: a
  /// list naming it without one of them is a `400` naming `scopes`, once per
  /// missing scope.
  final core.List<PublishableKeyScope> scopes;

  /// Reads a `PublishableKeyCreateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static PublishableKeyCreateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return PublishableKeyCreateParams(
      name: wire.field(map, 'name', wire.string),
      scopes: wire.field(
        map,
        'scopes',
        wire.listOf(PublishableKeyScope.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'name': name,
    'scopes': scopes,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PublishableKeyCreateParams &&
          other.name == name &&
          wire.same(other.scopes, scopes));

  @core.override
  core.int get hashCode => core.Object.hashAll([name, wire.hashOf(scopes)]);
}
