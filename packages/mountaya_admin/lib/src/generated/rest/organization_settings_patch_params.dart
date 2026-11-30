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

import 'package:mountaya_client/src/generated/rest/embedded_studio_default_props.dart';
import 'package:mountaya_client/src/generated/rest/embedded_studio_safety_rules.dart';
import 'package:mountaya_client/src/generated/rest/embedded_studio_theme.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// A partial update to the settings that shape an organization's embeds: the
/// default props, the map theme, and the safety rules. Every group is optional:
/// only the groups present in the request are replaced; the rest are preserved.
/// The organization's limits, its per-minute rate limits and monthly allowances
/// among them, are deliberately absent: they are set by its agreement rather
/// than by a caller, so no operation in this contract writes them.
///
/// Three safety rules are set by Mountaya rather than by the caller:
/// `safety_rules.with_overlays` and `safety_rules.with_overlays_control` on
/// every organization, and `safety_rules.domains` on an organization covered by
/// an agreement. A `safety_rules` group carries them as every group carries all
/// its fields, and must carry them as they stand: a request that changes any of
/// them is a `403` naming that field, and nothing in the request is applied.
final class OrganizationSettingsPatchParams {
  /// Creates an `OrganizationSettingsPatchParams` from the properties it is
  /// given.
  const OrganizationSettingsPatchParams({
    this.default_props,
    this.theme,
    this.safety_rules,
  });

  /// What an embed starts with when it names nothing itself. Sent whole: the
  /// object REPLACES the stored one rather than merging into it, and every
  /// field in it is required, so a group that leaves one out is a 400 rather
  /// than a partial change.
  final EmbeddedStudioDefaultProps? default_props;

  /// The organization's colors and typography for an embed. Sent whole: the
  /// object REPLACES the stored one rather than merging into it, and every
  /// field in it is required.
  final EmbeddedStudioTheme? theme;

  /// The ceilings an embed cannot raise. Sent whole: the object REPLACES the
  /// stored one rather than merging into it, and every rule in it is required,
  /// `require_session_token` included, so a group that leaves one out is a 400
  /// rather than a change that drops it. `with_overlays`,
  /// `with_overlays_control`, and `domains` on an organization covered by an
  /// agreement, are sent as they stand, since Mountaya sets them: changing any
  /// of them is a `403`.
  final EmbeddedStudioSafetyRules? safety_rules;

  /// Reads an `OrganizationSettingsPatchParams` from the JSON object the
  /// contract describes, ignoring every key it does not declare.
  static OrganizationSettingsPatchParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return OrganizationSettingsPatchParams(
      default_props: wire.fieldOrNull(
        map,
        'default_props',
        EmbeddedStudioDefaultProps.fromJson,
      ),
      theme: wire.fieldOrNull(map, 'theme', EmbeddedStudioTheme.fromJson),
      safety_rules: wire.fieldOrNull(
        map,
        'safety_rules',
        EmbeddedStudioSafetyRules.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'default_props': ?default_props?.toJson(),
    'theme': ?theme?.toJson(),
    'safety_rules': ?safety_rules?.toJson(),
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is OrganizationSettingsPatchParams &&
          other.default_props == default_props &&
          other.theme == theme &&
          other.safety_rules == safety_rules);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([default_props, theme, safety_rules]);
}
