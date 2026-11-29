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

/// A minimum/maximum range. Units depend on the context in which it is used.
///
/// Every property may be null: a field the caller did not select is absent from
/// the answer, and Dart cannot compute a result type from a selection.
final class MetricRange {
  /// Creates a `MetricRange` from the properties it is given.
  const MetricRange({this.max, this.min});

  /// Upper bound of the range.
  final core.double? max;

  /// Lower bound of the range.
  final core.double? min;

  /// Reads a `MetricRange` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static MetricRange fromJson(core.Object? json) {
    final map = wire.object(json);
    return MetricRange(
      max: wire.fieldOrNull(map, 'max', wire.number),
      min: wire.fieldOrNull(map, 'min', wire.number),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {'max': ?max, 'min': ?min};

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is MetricRange && other.max == max && other.min == min);

  @core.override
  core.int get hashCode => core.Object.hashAll([max, min]);
}
