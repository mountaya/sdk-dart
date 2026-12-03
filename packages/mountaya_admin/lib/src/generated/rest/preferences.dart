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

/// A user's own display preferences: the language they read in, the theme they
/// see, and the four units every figure this API returns is rendered in. They
/// belong to the PERSON rather than to an organization, so they follow the user
/// across every organization they are a member of.
///
/// They shape rendering only. Nothing here changes what an operation returns: a
/// distance comes back in meters whichever length unit is set, and a client
/// formats it. The organization's own defaults, which seed what an embed shows
/// a visitor who has no preferences of their own, are in
/// `OrganizationSettings`.
final class Preferences {
  /// Creates a `Preferences` from the properties it is given.
  const Preferences({
    required this.language,
    required this.theme,
    required this.length,
    required this.pace,
    required this.slope,
    required this.temperature,
  });

  /// The language user-facing content is written in.
  final Language language;

  /// The color theme the interface is painted in.
  final Theme theme;

  /// The measurement system distances, elevations and lengths are shown in.
  final UnitLength length;

  /// The form a travel rate is shown in, time over distance or distance over
  /// time.
  final UnitPace pace;

  /// The unit a gradient is shown in.
  final UnitSlope slope;

  /// The unit a temperature is shown in.
  final UnitTemperature temperature;

  /// Reads a `Preferences` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static Preferences fromJson(core.Object? json) {
    final map = wire.object(json);
    return Preferences(
      language: wire.field(map, 'language', Language.fromJson),
      theme: wire.field(map, 'theme', Theme.fromJson),
      length: wire.field(map, 'length', UnitLength.fromJson),
      pace: wire.field(map, 'pace', UnitPace.fromJson),
      slope: wire.field(map, 'slope', UnitSlope.fromJson),
      temperature: wire.field(map, 'temperature', UnitTemperature.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'language': language,
    'theme': theme,
    'length': length,
    'pace': pace,
    'slope': slope,
    'temperature': temperature,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is Preferences &&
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
