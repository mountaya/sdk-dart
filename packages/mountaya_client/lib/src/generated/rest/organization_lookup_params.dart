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

/// The publishable key to resolve an organization from. It is the key itself
/// rather than an identifier, because the caller is an embed host that has been
/// handed a key and nothing else: if it knew the organization id it would read
/// `getOrganization` instead.
final class OrganizationLookupParams {
  /// Creates an `OrganizationLookupParams` from the properties it is given.
  const OrganizationLookupParams({required this.publishable_key});

  /// The publishable key to resolve. It is sent in the BODY rather than in the
  /// `X-API-Key` header, and that is the whole shape of this operation: the key
  /// is the subject of the question, not the credential answering it.
  ///
  /// A key that does not exist, one that has been revoked, one that carries
  /// neither the `publishing` scope nor the `studio-embedded` scope that
  /// includes it, and one whose organization has been canceled all answer 404
  /// alike, so this cannot be used to sort real keys from invented ones.
  final core.String publishable_key;

  /// Reads an `OrganizationLookupParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OrganizationLookupParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationLookupParams(
      publishable_key: wire.field(map, 'publishable_key', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'publishable_key': publishable_key,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationLookupParams &&
          other.publishable_key == publishable_key);

  @core.override
  core.int get hashCode => core.Object.hashAll([publishable_key]);
}
