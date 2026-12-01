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

/// A change to the organization's own identity, merged into what is stored: a
/// field left out keeps its value. The display name is the whole of what is
/// settable here: settings and entitlements each have their own surface or none
/// at all, so a rename cannot carry one of them along by accident. An empty
/// object changes nothing and is answered with the organization as it stands.
final class OrganizationUpdateParams {
  /// Creates an `OrganizationUpdateParams` from the properties it is given.
  const OrganizationUpdateParams({this.name});

  /// Display name of the organization: 2 to 30 characters as sent, and still at
  /// least 2 once leading and trailing whitespace is trimmed, which is the form
  /// it is stored in. Optional and not nullable: omit it to keep the current
  /// name. A name is one line: a tab, a line break or a line separator between
  /// two of its characters is a `400`, and one at either end is trimmed with
  /// the whitespace there.
  final core.String? name;

  /// Reads an `OrganizationUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OrganizationUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationUpdateParams(
      name: wire.fieldOrNull(map, 'name', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'name': ?name};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationUpdateParams && other.name == name);

  @core.override
  core.int get hashCode => core.Object.hashAll([name]);
}
