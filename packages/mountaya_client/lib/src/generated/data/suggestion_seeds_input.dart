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

/// Seed directives controlling which route candidates the server returns.
/// Combined with SuggestionsInput.candidates (the total result size), include
/// pins specific seeds into the result and exclude filters them out of the
/// fresh candidate pool. A seed appearing in both lists is VALIDATION_FAILED at
/// ["input", "seeds"]. The caller is responsible for passing the same
/// start/end/distance/points as the original request when reproducing a seed.
/// The server does not validate this, and mismatched inputs will produce a
/// different route even with the same seed.
final class SuggestionSeedsInput {
  /// Creates a `SuggestionSeedsInput` from the properties it is given.
  const SuggestionSeedsInput({this.exclude, this.include});

  /// Seeds to exclude from the fresh candidate pool, at most 100 (more is
  /// VALIDATION_FAILED at ["input", "seeds", "exclude"]). Any
  /// deterministically-generated seed matching a value in this list is skipped,
  /// so clients can ask for new variations that differ from ones they have
  /// already seen.
  final core.List<core.int>? exclude;

  /// Seeds to pin into the result, in the order provided, each returned as long
  /// as it still routes without crossing a hazard. There may be no more of them
  /// than `candidates`, and none may repeat; either refusal is
  /// VALIDATION_FAILED at ["input", "seeds", "include"]. Any remaining slots
  /// are filled with fresh candidates.
  final core.List<core.int>? include;

  /// Reads a `SuggestionSeedsInput` from the JSON object the contract
  /// describes, ignoring every key it does not declare.
  static SuggestionSeedsInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return SuggestionSeedsInput(
      exclude: wire.fieldOrNull(map, 'exclude', wire.listOf(wire.integer)),
      include: wire.fieldOrNull(map, 'include', wire.listOf(wire.integer)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'exclude': ?exclude,
    'include': ?include,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SuggestionSeedsInput &&
          wire.same(other.exclude, exclude) &&
          wire.same(other.include, include));

  @core.override
  core.int get hashCode =>
      core.Object.hashAll([wire.hashOf(exclude), wire.hashOf(include)]);
}
