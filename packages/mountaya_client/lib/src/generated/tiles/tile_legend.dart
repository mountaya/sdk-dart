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
import 'locales.dart';
import 'tile_legend_kind.dart';
import 'tile_legend_step.dart';
import 'unit_legend.dart';

/// Legend describing how to read a layer's symbology: the localized title, the
/// measurement unit, and the ordered color steps. Used to render a map legend
/// UI; not consumed by the map style itself.
final class TileLegend {
  /// Creates a `TileLegend` from the properties it is given.
  const TileLegend({this.kind, required this.locales, this.steps, this.unit});

  /// How the legend is laid out: `row` draws the steps below as an ordered row
  /// of color swatches, and `compass` as a compass dial, for a directional
  /// overlay such as aspect/slope.
  final TileLegendKind? kind;

  /// The legend's title and step labels per language. A language absent here is
  /// null rather than missing, which is the case to fall back from.
  final Locales locales;

  /// Ordered color stops mapping a value (or bucket) to the color the layer
  /// paints for it, from low to high. Drives a graduated or categorical legend.
  final core.List<TileLegendStep>? steps;

  /// The unit the step values are measured in, for the suffix a legend prints
  /// beside each one. Absent when the steps are categories rather than
  /// quantities.
  final UnitLegend? unit;

  /// Reads a `TileLegend` from the JSON object the contract describes, ignoring
  /// every key it does not declare.
  static TileLegend fromJson(core.Object? json) {
    final map = wire.object(json);
    return TileLegend(
      kind: wire.fieldOrNull(map, 'kind', TileLegendKind.fromJson),
      locales: wire.field(map, 'locales', Locales.fromJson),
      steps: wire.fieldOrNull(
        map,
        'steps',
        wire.listOf(TileLegendStep.fromJson),
      ),
      unit: wire.fieldOrNull(map, 'unit', UnitLegend.fromJson),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'kind': ?kind,
    'locales': locales.toJson(),
    'steps': ?wire.orNull(steps, (v0) => [for (final e0 in v0) e0.toJson()]),
    'unit': ?unit,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is TileLegend &&
          other.kind == kind &&
          other.locales == locales &&
          wire.same(other.steps, steps) &&
          other.unit == unit);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([kind, locales, wire.hashOf(steps), unit]);
}
