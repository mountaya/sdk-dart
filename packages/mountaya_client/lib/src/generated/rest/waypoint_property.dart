// GENERATED FILE. DO NOT EDIT.
//
// Printed by `dart run tool/generate.dart` from `sdk/model.json` of
// mountaya/schemas, contract v0.10.0, model digest
// 4a5cea2609a33c4733e809e1cef3bc6ad90461551fbd4841d58989109c2890c2.
// Every name is the contract's, verbatim, its casing included, but an
// enum member's, which is its words in lowerCamelCase (SPEC.md section 3):
// a wrong shape is a defect in the contract's description, fixed there and
// printed again.

// ignore_for_file: non_constant_identifier_names, unintended_html_in_doc_comment

import 'dart:core' as core;

import '../wire.dart' as wire;
import 'waypoint_property_format.dart';

/// A customer-defined fact about a waypoint, carried as a labelled key-value
/// pair.
///
/// The shape is fixed even though the vocabulary is not: `key` identifies the
/// field across waypoints so it can be read programmatically, `label` is what a
/// reader sees, and `format` tells a renderer how to present `value` without
/// inspecting it. This is deliberately not an open JSON object: a closed shape
/// stays typed in every generated client and queryable through the Data API.
final class WaypointProperty {
  /// Creates a `WaypointProperty` from the properties it is given.
  ///
  /// `format` is a setter, assigned in a cascade after the type is built.
  WaypointProperty({
    required this.key,
    required this.label,
    required this.value,
  });

  /// How `value` should be rendered. Null is equivalent to `text`, and is what
  /// a client sends when it has no opinion.
  ///
  /// It has three states. Left unassigned, it is not sent, and a value already
  /// stored is left as it is. Assigned a value, it is sent. Assigned `null`, it
  /// is sent as `null`, which clears a stored value. It is a setter, written in
  /// a cascade after the type is built.
  WaypointPropertyFormat? get format => _format?.value;

  /// Assigns `format`, `null` included, which is then sent.
  set format(WaypointPropertyFormat? value) =>
      _format = wire.Assigned<WaypointPropertyFormat?>(value);

  wire.Assigned<WaypointPropertyFormat?>? _format;

  /// Stable machine-readable identifier for this field, as a lowercase slug.
  /// Unique within a waypoint. Reuse the same key across waypoints so readers
  /// can line the field up into a column.
  final core.String key;

  /// Human-readable name of this field, shown to readers. Trimmed of leading
  /// and trailing whitespace, and refused with a 400 when nothing is left.
  final core.String label;

  /// The field's value, always carried as a string.
  ///
  /// `format` says how to interpret it, and IS ENFORCED: a value declared
  /// `number` must parse as a finite number written in base ten, one declared
  /// `distance` or `duration` as such a number of zero or more, since no length
  /// or span is negative, one declared `date` must be an RFC 3339 instant, and
  /// one declared `url` must be an absolute `http` or `https` address. A
  /// renderer links that last one, so the same scheme rule the contact URLs
  /// keep applies here. `text` accepts anything within the length ceiling. An
  /// empty value passes whatever the format.
  ///
  /// A `date` carries a TIME as well as a day, like every other instant on this
  /// API, and is written as a full `date-time`. A bare `YYYY-MM-DD` is accepted
  /// on write too, because it is a well-formed RFC 3339 date; a renderer reads
  /// one as midnight.
  ///
  /// The two measured formats carry the same BASE UNITS every other measure on
  /// this API does, so a reader formats them into the units their audience
  /// prefers rather than guessing: `distance` is METERS and `duration` is
  /// SECONDS. A field declared `distance` with the value `12000` is twelve
  /// kilometers.
  ///
  /// A value that does not match the format it declares is refused rather than
  /// coerced: a renderer told the field is a distance and handed `soon` has no
  /// honest way to draw it, and silently printing the text makes the format a
  /// suggestion.
  final core.String value;

  /// Reads a `WaypointProperty` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static WaypointProperty fromJson(core.Object? json) {
    final map = wire.object(json);
    final result = WaypointProperty(
      key: wire.field(map, 'key', wire.string),
      label: wire.field(map, 'label', wire.string),
      value: wire.field(map, 'value', wire.string),
    );
    if (map.containsKey('format')) {
      result.format = wire.fieldOrNull(
        map,
        'format',
        WaypointPropertyFormat.fromJson,
      );
    }
    return result;
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    if (_format case final assigned?) 'format': assigned.value,
    'key': key,
    'label': label,
    'value': value,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is WaypointProperty &&
          other._format == _format &&
          other.key == key &&
          other.label == label &&
          other.value == value);

  @core.override
  core.int get hashCode => core.Object.hashAll([_format, key, label, value]);
}
