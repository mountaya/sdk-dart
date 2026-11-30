// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 744f3d240ba3e214356b9940d4f1f2adb529efc333273dbdb36819f1f469eb40.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: implementation_imports, non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// A single credential input a provider requires, as advertised by the AI
/// provider catalog. It is non-sensitive metadata describing the field to
/// collect (its key and a display label); it never carries a value.
final class AiCredentialField {
  /// Creates an `AiCredentialField` from the properties it is given.
  const AiCredentialField({required this.key, required this.label});

  /// The stable credential map key to submit under
  /// AiProviderConfigParams.credential (for example "api_key"). A snake_case
  /// slug, bounded the way every other key on this surface is.
  final core.String key;

  /// A human-readable field name for a configuration form.
  final core.String label;

  /// Reads an `AiCredentialField` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static AiCredentialField fromJson(core.Object? json) {
    final map = wire.object(json);
    return AiCredentialField(
      key: wire.field(map, 'key', wire.string),
      label: wire.field(map, 'label', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'key': key, 'label': label};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is AiCredentialField && other.key == key && other.label == label);

  @core.override
  core.int get hashCode => core.Object.hashAll([key, label]);
}
