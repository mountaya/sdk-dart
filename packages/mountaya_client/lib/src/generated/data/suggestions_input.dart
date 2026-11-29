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
import 'activity_slug.dart';
import 'suggestion_seeds_input.dart';

/// Input for generating route suggestions matching distance constraints.
final class SuggestionsInput {
  /// Creates a `SuggestionsInput` from the properties it is given.
  const SuggestionsInput({
    required this.activity,
    this.ascent,
    required this.candidates,
    required this.distance,
    this.end,
    this.points,
    this.seeds,
    this.speed,
    required this.start,
  });

  /// Activity to use for routing. BACKCOUNTRY_SKIING, GRAVEL_BIKE and
  /// MOUNTAIN_BIKE have no routing and are VALIDATION_FAILED at ["input",
  /// "activity"].
  final ActivitySlug activity;

  /// Target elevation gain (ascent) in meters, a finite number, 0 or more (a
  /// negative value, NaN or Infinity is VALIDATION_FAILED at ["input",
  /// "ascent"]). A positive target ranks fresh candidates by their distance and
  /// ascent gaps combined, and drops every fresh candidate whose ascent is more
  /// than 50% above or below it, so fewer routes than `candidates`, or none,
  /// can come back with no error. Only a candidate that failed on Mountaya's
  /// side adds an error to such an answer (see `start` for when it is asked for
  /// once more, and SuggestionsResult.routes). A pinned seed is kept whatever
  /// its ascent. Example: 800.0 for 800 m of climbing.
  final core.double? ascent;

  /// Number of route candidates to generate. Must be between 1 and 10. Each
  /// candidate uses a different random seed, producing different route shapes.
  /// Example: 3 for three route options.
  final core.int candidates;

  /// Target total distance for the route in meters, greater than 0 and at most
  /// 100 km, the routing engine's own ceiling for a route and for a loop. For a
  /// point-to-point route it must also be at least the straight-line distance
  /// from `start` to `end`. Either refusal is VALIDATION_FAILED at ["input",
  /// "distance"]. Example: 20000 for a 20 km route.
  ///
  /// A target, not a promise. Candidates are shaped toward it while they are
  /// being built, and the distance reported back is measured from each
  /// candidate's finished geometry, so a loop in particular may land short of
  /// it. Rank on the returned value rather than assuming the target was met.
  final core.double distance;

  /// End point as [longitude, latitude] (WGS 84): exactly two numbers, a
  /// longitude between -180 and 180 and a latitude between -90 and 90
  /// (VALIDATION_FAILED at ["input", "end"] otherwise). When omitted, the route
  /// loops back to the start point. When provided and different from start,
  /// generates a point-to-point route shaped to meet the target distance.
  /// Example: [6.7113, 45.8929] (Saint-Gervais-les-Bains).
  final core.List<core.double>? end;

  /// Number of route shaping points (2-10, default 5). Higher values produce
  /// rounder, more circular loops. Only applies to loop routes. Example: 5
  /// (default). Higher values (8-10) produce rounder loops.
  final core.int? points;

  /// Optional directives to pin specific seeds into the result (include) and/or
  /// avoid specific seeds when generating fresh candidates (exclude). Useful to
  /// reproduce previously-returned routes, discover new variations different
  /// from ones already seen, or both in one call. See SuggestionSeedsInput for
  /// details.
  final SuggestionSeedsInput? seeds;

  /// Travel speed in km/h on LEVEL ground, a finite number greater than 0
  /// (anything else, NaN and Infinity included, is VALIDATION_FAILED at
  /// ["input", "speed"]). When provided, it replaces the selected activity's
  /// default as the flat pace the travel-time model starts from.
  ///
  /// It is not the speed the route is travelled at: the model resolves a speed
  /// per stretch from this pace and the ground (slower on a climb, faster on a
  /// descent, and slower again over a coarse surface or a technical trail),
  /// caps each stretch at the activity's maximum speed (see SpeedInfo), and
  /// integrates the duration over that. Read `analysis.speedInfo` for what each
  /// stretch resolved to. While no stretch reaches that cap, duration is
  /// inversely proportional to this figure, so halving it doubles the duration.
  /// Example: 4.5 for hiking, 25.0 for road cycling.
  final core.double? speed;

  /// Starting point as [longitude, latitude] (WGS 84): exactly two numbers, a
  /// longitude between -180 and 180 and a latitude between -90 and 90
  /// (VALIDATION_FAILED at ["input", "start"] otherwise). Example: [6.8712,
  /// 45.9231] (Chamonix).
  ///
  /// When no hazard-free candidate can be generated from the given points, the
  /// request fails with VALIDATION_FAILED at ["input", "start"] rather than
  /// returning one that crosses something, and so does a request for which no
  /// candidate can be routed at all because the routing engine finds no
  /// routable point or no route for any of them. A candidate that failed on
  /// Mountaya's side is asked for once more when the answer would otherwise
  /// fall short or fail because of it and the request's time budget leaves
  /// room, and one that answers then leaves these answers as they are. When no
  /// candidate survives and one of them failed on Mountaya's side, the request
  /// is INTERNAL_ERROR instead, whichever candidate finished first.
  final core.List<core.double> start;

  /// Reads a `SuggestionsInput` from the JSON object the contract describes,
  /// ignoring every key it does not declare.
  static SuggestionsInput fromJson(core.Object? json) {
    final map = wire.object(json);
    return SuggestionsInput(
      activity: wire.field(map, 'activity', ActivitySlug.fromJson),
      ascent: wire.fieldOrNull(map, 'ascent', wire.number),
      candidates: wire.field(map, 'candidates', wire.integer),
      distance: wire.field(map, 'distance', wire.number),
      end: wire.fieldOrNull(map, 'end', wire.listOf(wire.number)),
      points: wire.fieldOrNull(map, 'points', wire.integer),
      seeds: wire.fieldOrNull(map, 'seeds', SuggestionSeedsInput.fromJson),
      speed: wire.fieldOrNull(map, 'speed', wire.number),
      start: wire.field(map, 'start', wire.listOf(wire.number)),
    );
  }

  /// The JSON object the contract describes.
  core.Map<core.String, core.Object?> toJson() => {
    'activity': activity,
    'ascent': ?ascent,
    'candidates': candidates,
    'distance': distance,
    'end': ?end,
    'points': ?points,
    'seeds': ?seeds?.toJson(),
    'speed': ?speed,
    'start': start,
  };

  @core.override
  core.bool operator ==(core.Object other) =>
      core.identical(this, other) ||
      (other is SuggestionsInput &&
          other.activity == activity &&
          other.ascent == ascent &&
          other.candidates == candidates &&
          other.distance == distance &&
          wire.same(other.end, end) &&
          other.points == points &&
          other.seeds == seeds &&
          other.speed == speed &&
          wire.same(other.start, start));

  @core.override
  core.int get hashCode => core.Object.hashAll([
    activity,
    ascent,
    candidates,
    distance,
    wire.hashOf(end),
    points,
    seeds,
    speed,
    wire.hashOf(start),
  ]);
}
