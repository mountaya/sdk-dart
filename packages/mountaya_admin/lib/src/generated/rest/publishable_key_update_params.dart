// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

import 'publishable_key_scope.dart';

/// A change to a publishable key. Both fields are optional; an omitted field
/// keeps its current value. `scopes` is replaced whole rather than merged, so a
/// request that sends it lists every scope the key is to keep, and a scope left
/// out is removed. An empty `scopes` list is a 400, and none is added to the
/// ones listed.
final class PublishableKeyUpdateParams {
  /// Creates a `PublishableKeyUpdateParams` from the properties it is given.
  const PublishableKeyUpdateParams({this.name, this.scopes});

  /// Display name of the publishable key. Omit to keep the current value. When
  /// sent, it is 2 to 30 characters as sent, and still at least 2 once leading
  /// and trailing whitespace is trimmed, which is the form it is stored in. A
  /// name is one line: a tab, a line break or a line separator between two of
  /// its characters is a `400`, and one at either end is trimmed with the
  /// whitespace there.
  final core.String? name;

  /// The scopes the key carries from now on, each at most once, replacing the
  /// list it held. Omit to keep the current scopes. A key carries at least one:
  /// an empty list is a `400` naming `scopes`. A scope the key does not already
  /// carry is granted only while the organization holds its product, so one it
  /// does not hold is a `402` naming its position in the list; a scope the key
  /// already carries is kept whatever has become of its product. `management`
  /// is carried alone: a list naming it beside another scope is a `400` naming
  /// the position of each scope beside it. `studio-embedded` is carried with
  /// `tiles` and `data`: a list naming it without one of them is a `400` naming
  /// `scopes`, once per missing scope, whatever the key carries now.
  final core.List<PublishableKeyScope>? scopes;

  /// Reads a `PublishableKeyUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static PublishableKeyUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return PublishableKeyUpdateParams(
      name: wire.fieldOrNull(map, 'name', wire.string),
      scopes: wire.fieldOrNull(
        map,
        'scopes',
        wire.listOf(PublishableKeyScope.fromJson),
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'name': ?name,
    'scopes': ?scopes,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PublishableKeyUpdateParams &&
          other.name == name &&
          wire.same(other.scopes, scopes));

  @core.override
  core.int get hashCode => core.Object.hashAll([name, wire.hashOf(scopes)]);
}
