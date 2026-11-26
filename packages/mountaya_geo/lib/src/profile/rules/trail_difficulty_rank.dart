import 'package:mountaya_client/rest_schema.dart' as rest_schema;

/// The rank of [difficulty], a trail difficulty as the wire's
/// `TrailDifficultyType` spells it, within its scale, the
/// `trailDifficultyRank` `geo/profile-characteristics.json` declares: the SAC
/// hiking scale from `hiking`, 1, to `difficult-alpine-hiking`, 6, and the
/// mountain-biking scale from `mtb-0`, 0, to `mtb-6`, 6.
///
/// `null` for `unknown`, a way that carries no difficulty, and for a grade the
/// contract adds after this build: neither has a place on the range.
int? trailDifficultyRank(rest_schema.TrailDifficultyType difficulty) =>
    switch (difficulty) {
      rest_schema.TrailDifficultyType.hiking => 1,
      rest_schema.TrailDifficultyType.mountainHiking => 2,
      rest_schema.TrailDifficultyType.demandingMountainHiking => 3,
      rest_schema.TrailDifficultyType.alpineHiking => 4,
      rest_schema.TrailDifficultyType.demandingAlpineHiking => 5,
      rest_schema.TrailDifficultyType.difficultAlpineHiking => 6,
      rest_schema.TrailDifficultyType.mtb0 => 0,
      rest_schema.TrailDifficultyType.mtb1 => 1,
      rest_schema.TrailDifficultyType.mtb2 => 2,
      rest_schema.TrailDifficultyType.mtb3 => 3,
      rest_schema.TrailDifficultyType.mtb4 => 4,
      rest_schema.TrailDifficultyType.mtb5 => 5,
      rest_schema.TrailDifficultyType.mtb6 => 6,
      _ => null,
    };
