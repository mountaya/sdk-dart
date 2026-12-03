// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// ae129dc290be0275335dd1a351710770ffb5d7d931ad1a311dd6679195a2a401.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The former value of each field an `organization.ai_provider_config.updated`
/// event's change moved, as its `data.previous_attributes` carries them, each
/// typed as `AiProviderConfigEventObject` types it.
final class OrganizationAiProviderConfigUpdatedPreviousAttributes {
  /// The attributes given, the fields the change [moved] named by name.
  const OrganizationAiProviderConfigUpdatedPreviousAttributes({
    this.model,
    this.credential_hint,
    this.moved = const {},
  });

  /// The provider's model agent runs use.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.String? model;

  /// The last four characters of the stored credential, as
  /// `getOrganizationAiProviderConfig` shows them, and empty for a credential
  /// shorter than 12 characters, of which four would be too large a part.
  ///
  /// The value it held before the change, and `null` where the change did not
  /// move it.
  final core.String? credential_hint;

  /// The fields the change moved, by name, each of which the attributes hold.
  final core.Set<core.String> moved;

  /// Reads the attributes from `data.previous_attributes`, ignoring every field
  /// the type does not name.
  static OrganizationAiProviderConfigUpdatedPreviousAttributes fromJson(
    core.Object? json,
  ) {
    final map = wire.object(json);
    return OrganizationAiProviderConfigUpdatedPreviousAttributes(
      model: wire.fieldOrNull(map, 'model', wire.string),
      credential_hint: wire.fieldOrNull(map, 'credential_hint', wire.string),
      moved: wire.keysOf(map, ['model', 'credential_hint']),
    );
  }

  /// The attributes as `data.previous_attributes` carries them, each field
  /// moved and no other.
  core.Map<core.String, core.Object?> toJson() => {
    if (moved.contains('model')) 'model': model,
    if (moved.contains('credential_hint')) 'credential_hint': credential_hint,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationAiProviderConfigUpdatedPreviousAttributes &&
          other.model == model &&
          other.credential_hint == credential_hint &&
          wire.same(other.moved, moved));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([model, credential_hint, wire.hashOf(moved)]);
}
