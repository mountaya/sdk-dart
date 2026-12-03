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

import 'package:mountaya_client/src/generated/rest/language.dart';
import 'package:mountaya_client/src/generated/rest/theme.dart';
import 'package:mountaya_client/src/generated/rest/unit_length.dart';
import 'package:mountaya_client/src/generated/rest/unit_pace.dart';
import 'package:mountaya_client/src/generated/rest/unit_slope.dart';
import 'package:mountaya_client/src/generated/rest/unit_temperature.dart';
import 'package:mountaya_client/src/generated/wire.dart' as wire;

/// The preferences to change. Every field is optional and each one is
/// independent: send only what is changing, and the rest is left as it is.
///
/// There is nothing to clear. A preference always has a value, so there is no
/// null and no empty string here; omitting a field is the only way to leave it
/// alone, and sending one is the only way to change it. A value outside a
/// field's closed set is a 400 naming that field, the empty string included,
/// which is not a member of any of the six.
final class PreferencesUpdateParams {
  /// Creates a `PreferencesUpdateParams` from the properties it is given.
  const PreferencesUpdateParams({
    this.language,
    this.theme,
    this.length,
    this.pace,
    this.slope,
    this.temperature,
  });

  /// The language user-facing content is written in. Optional and not nullable:
  /// omit it to keep the current language.
  final Language? language;

  /// The color theme the interface is painted in. Optional and not nullable:
  /// omit it to keep the current theme.
  final Theme? theme;

  /// The measurement system distances, elevations and lengths are shown in.
  /// Optional and not nullable: omit it to keep the current system.
  final UnitLength? length;

  /// The form a travel rate is shown in, time over distance or distance over
  /// time. Optional and not nullable: omit it to keep the current form.
  final UnitPace? pace;

  /// The unit a gradient is shown in. Optional and not nullable: omit it to
  /// keep the current unit.
  final UnitSlope? slope;

  /// The unit a temperature is shown in. Optional and not nullable: omit it to
  /// keep the current unit.
  final UnitTemperature? temperature;

  /// Reads a `PreferencesUpdateParams` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static PreferencesUpdateParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return PreferencesUpdateParams(
      language: wire.fieldOrNull(map, 'language', Language.fromJson),
      theme: wire.fieldOrNull(map, 'theme', Theme.fromJson),
      length: wire.fieldOrNull(map, 'length', UnitLength.fromJson),
      pace: wire.fieldOrNull(map, 'pace', UnitPace.fromJson),
      slope: wire.fieldOrNull(map, 'slope', UnitSlope.fromJson),
      temperature: wire.fieldOrNull(
        map,
        'temperature',
        UnitTemperature.fromJson,
      ),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'language': ?language,
    'theme': ?theme,
    'length': ?length,
    'pace': ?pace,
    'slope': ?slope,
    'temperature': ?temperature,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is PreferencesUpdateParams &&
          other.language == language &&
          other.theme == theme &&
          other.length == length &&
          other.pace == pace &&
          other.slope == slope &&
          other.temperature == temperature);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([language, theme, length, pace, slope, temperature]);
}
