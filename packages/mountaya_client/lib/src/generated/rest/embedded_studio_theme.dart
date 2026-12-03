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
import 'embedded_studio_theme_colors.dart';

/// The visual theme an embed renders with, part of an organization's Map
/// Publishing settings. It carries colors, and it is an object rather than a
/// color scale hoisted onto the settings so that a typographic or spacing
/// dimension is an added property rather than a reshaped one.
final class EmbeddedStudioTheme {
  /// Creates an `EmbeddedStudioTheme` from the properties it is given.
  const EmbeddedStudioTheme({required this.colors});

  /// The color scale an embed renders with.
  final EmbeddedStudioThemeColors colors;

  /// Reads an `EmbeddedStudioTheme` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static EmbeddedStudioTheme fromJson(core.Object? json) {
    final map = wire.object(json);
    return EmbeddedStudioTheme(
      colors: wire.field(map, 'colors', EmbeddedStudioThemeColors.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'colors': colors.toJson()};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is EmbeddedStudioTheme && other.colors == colors);

  @core.override
  core.int get hashCode => core.Object.hashAll([colors]);
}
