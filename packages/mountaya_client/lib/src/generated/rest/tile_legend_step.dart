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

/// A single legend entry pairing a color with the value or bucket it
/// represents.
final class TileLegendStep {
  /// Creates a `TileLegendStep` from the properties it is given.
  const TileLegendStep({required this.color, required this.step});

  /// CSS color the layer paints for this step (e.g. "#1c7ed6"). Matches the
  /// color used in the layer's paint expression.
  ///
  /// Case-insensitive, unlike the colors on an itinerary's segments, waypoints
  /// and segment groups. Those are values a caller wrote, normalized to the
  /// six-digit lowercase form on the way in; this one is read from the layer's
  /// own palette and served in whatever case that palette is written in.
  /// Compare these case-insensitively rather than by string equality.
  final core.String color;

  /// Label for the value or bucket this color represents, such as a threshold
  /// like "20" or a range like "25 - 30". It is the same in every language: the
  /// legend's translated text is in its `locales`.
  final core.String step;

  /// Reads a `TileLegendStep` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static TileLegendStep fromJson(core.Object? json) {
    final map = wire.object(json);
    return TileLegendStep(
      color: wire.field(map, 'color', wire.string),
      step: wire.field(map, 'step', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'color': color,
    'step': step,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TileLegendStep && other.color == color && other.step == step);

  @core.override
  core.int get hashCode => core.Object.hashAll([color, step]);
}
