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

/// Theme colors applied by an embed's map: the 10-stop UI color scale.
final class EmbeddedStudioThemeColors {
  /// Creates an `EmbeddedStudioThemeColors` from the properties it is given.
  const EmbeddedStudioThemeColors({required this.ui});

  /// The 10-stop UI color scale, ordered lightest to darkest. Exactly 10
  /// entries: a shorter or longer array is rejected rather than padded.
  ///
  /// Six-digit form only, and case-insensitive: a scale is stored and returned
  /// in the case it was written in rather than normalized, so compare these
  /// case-insensitively. `segments_color`, which is a color rather than a
  /// scale, is the one that is lowercased on the way in.
  final core.List<core.String> ui;

  /// Reads an `EmbeddedStudioThemeColors` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static EmbeddedStudioThemeColors fromJson(core.Object? json) {
    final map = wire.object(json);
    return EmbeddedStudioThemeColors(
      ui: wire.field(map, 'ui', wire.listOf(wire.string)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'ui': ui};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is EmbeddedStudioThemeColors && wire.same(other.ui, ui));

  @core.override
  core.int get hashCode => core.Object.hashAll([wire.hashOf(ui)]);
}
