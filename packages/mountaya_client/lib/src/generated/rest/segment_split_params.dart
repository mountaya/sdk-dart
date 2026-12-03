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

/// Parameters for splitting a segment in two.
///
/// The split point is given as a fraction of the segment's length, not as a
/// coordinate. A fraction is engine-independent, exactly expressible, and
/// eliminates the whole class of "the point is not on the line" failures a
/// coordinate would introduce: the client snaps its map click to the polyline
/// and converts it to a fraction, and the server projects that fraction back
/// onto the stored geometry. The server refuses a split that lands within 10 m
/// of either endpoint, since a small fraction is degenerate on a short segment.
///
/// The two halves may be named by the client. Naming is the client's concern
/// because the server cannot compose copy in the caller's language; it enforces
/// the same length constraint as every other segment name.
final class SegmentSplitParams {
  /// Creates a `SegmentSplitParams` from the properties it is given.
  const SegmentSplitParams({
    this.first_name,
    required this.fraction,
    this.second_name,
  });

  /// Display name for the first half, the one that keeps the original segment's
  /// identifier. Omit to leave the original's name unchanged. 2 to 30
  /// characters as sent; leading and trailing whitespace is then trimmed, and
  /// what remains must still be at least 2 characters. A name is one line: a
  /// tab, a line break or a line separator between two of its characters is a
  /// `400`, and one at either end is trimmed with the whitespace there.
  final core.String? first_name;

  /// Position of the split along the segment, as a fraction of its length in
  /// the open interval (0, 1). 0.5 splits it in half.
  final core.double fraction;

  /// Display name for the second half, the segment created after the first.
  /// Omit to inherit the original's name. 2 to 30 characters as sent; leading
  /// and trailing whitespace is then trimmed, and what remains must still be at
  /// least 2 characters. A name is one line: a tab, a line break or a line
  /// separator between two of its characters is a `400`, and one at either end
  /// is trimmed with the whitespace there.
  final core.String? second_name;

  /// Reads a `SegmentSplitParams` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SegmentSplitParams fromJson(core.Object? json) {
    final map = wire.object(json);
    return SegmentSplitParams(
      first_name: wire.fieldOrNull(map, 'first_name', wire.string),
      fraction: wire.field(map, 'fraction', wire.number),
      second_name: wire.fieldOrNull(map, 'second_name', wire.string),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'first_name': ?first_name,
    'fraction': fraction,
    'second_name': ?second_name,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SegmentSplitParams &&
          other.first_name == first_name &&
          other.fraction == fraction &&
          other.second_name == second_name);

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([first_name, fraction, second_name]);
}
