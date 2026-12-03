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
import 'embedded_studio_default_props.dart';
import 'embedded_studio_safety_rules.dart';
import 'embedded_studio_theme.dart';

/// The settings that shape an organization's embeds, its Map Publishing
/// settings, in three independent groups: the default props an embed starts
/// from, the safety rules constraining what an embed may do, and the map theme.
/// Each group is replaced whole rather than merged, so a partial update carries
/// the complete group it changes.
final class OrganizationSettings {
  /// Creates an `OrganizationSettings` from the properties it is given.
  const OrganizationSettings({
    required this.etag,
    required this.default_props,
    required this.safety_rules,
    required this.theme,
  });

  /// The version of the settings, the one the `ETag` of a read of them carries,
  /// opaque and compared whole. Send it as `If-Match` to make
  /// `patchOrganizationSettings` conditional. The settings are versioned apart
  /// from the organization's own fields, so a settings edit never refuses a
  /// rename made at the same moment, nor the other way round.
  final core.String etag;

  /// What an embed starts with when it names nothing itself: language, units,
  /// theme and the rest. An embed may override any of these per instance.
  final EmbeddedStudioDefaultProps default_props;

  /// The ceilings an embed cannot raise, whatever it asks for. Unlike
  /// `default_props`, these are enforced rather than defaulted: an embed that
  /// requests a zoom outside the allowed window is refused, not clamped
  /// silently by the client.
  final EmbeddedStudioSafetyRules safety_rules;

  /// The organization's colors and typography for an embed. Always present:
  /// unset fields carry their neutral value rather than being absent, so a
  /// renderer reads every one of them unconditionally.
  final EmbeddedStudioTheme theme;

  /// Reads an `OrganizationSettings` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static OrganizationSettings fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationSettings(
      etag: wire.field(map, 'etag', wire.string),
      default_props: wire.field(
        map,
        'default_props',
        EmbeddedStudioDefaultProps.fromJson,
      ),
      safety_rules: wire.field(
        map,
        'safety_rules',
        EmbeddedStudioSafetyRules.fromJson,
      ),
      theme: wire.field(map, 'theme', EmbeddedStudioTheme.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'etag': etag,
    'default_props': default_props.toJson(),
    'safety_rules': safety_rules.toJson(),
    'theme': theme.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationSettings &&
          other.etag == etag &&
          other.default_props == default_props &&
          other.safety_rules == safety_rules &&
          other.theme == theme);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([etag, default_props, safety_rules, theme]);
}
