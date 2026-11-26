import 'dart:math' as math;

import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../camera/rules/lines_of.dart';

/// What opens the id of the one segment a collapsed group stands as, `group:`
/// then the group's id.
///
/// A segment's own id is a UUID, which never holds a colon, so no stored
/// segment can carry it.
const String segmentGroupIdPrefix = 'group:';

/// An itinerary's chain of [segments], in chain order, projected for display
/// with each of its [groups] collapsed into one segment, so a group reads as
/// one leg (`geo.data.segment-groups`).
///
/// A group's members become one segment at the place of its first member in
/// the chain, the others dropped from where they stand. Its id is
/// [segmentGroupIdPrefix] then the group's id, and it carries the group's id,
/// name, colour, speed, revision, creator and creation instant, and the first
/// member's mode, position and start, with no description and no steps. Its
/// geometry is a GeometryCollection of every line its members hold, in chain
/// order, a directions member's vias left out. Each analysis range, slope,
/// speed, surface, way type and trail difficulty, is its member's own, its
/// indexes moved on by the count of positions the lines of the members before
/// it hold, so every band stands where it stood; the five lists are empty
/// where no member states an entry. Its road access ranges are moved on the
/// same way, a member that states none adding none, and are `null` where no
/// member states them: one member that states `[]`, analysed with no
/// restriction found, makes the group's `[]`, so a group with an analysed
/// member never reads as unanalysed. Distance, duration, ascent and descent
/// are summed and the altitude and gradient extremes taken across the
/// members, a figure a member leaves `null` left out, and `null` where none
/// states it.
///
/// A segment of no group, or of a group [groups] does not list, passes as
/// itself, the same instance, and with no group to collapse the answer is
/// [segments] itself.
List<rest_schema.ItinerarySegment> applySegmentGroups(
  List<rest_schema.ItinerarySegment> segments,
  List<rest_schema.ItinerarySegmentGroup> groups,
) {
  if (groups.isEmpty) return segments;
  final byId = {for (final group in groups) group.id: group};
  final members = <String, List<rest_schema.ItinerarySegment>>{};
  for (final segment in segments) {
    final groupId = segment.group_id;
    if (groupId != null && byId.containsKey(groupId)) {
      (members[groupId] ??= []).add(segment);
    }
  }
  if (members.isEmpty) return segments;
  final collapsed = <String>{};
  final projected = <rest_schema.ItinerarySegment>[];
  for (final segment in segments) {
    final group = switch (segment.group_id) {
      final String groupId => byId[groupId],
      null => null,
    };
    if (group == null) {
      projected.add(segment);
    } else if (collapsed.add(group.id)) {
      projected.add(
        _collapsedGroup(group, members[group.id] ?? [segment], segment),
      );
    }
  }
  return projected;
}

/// The one segment [group] stands as over its [members], in chain order,
/// [head] the first.
rest_schema.ItinerarySegment _collapsedGroup(
  rest_schema.ItinerarySegmentGroup group,
  List<rest_schema.ItinerarySegment> members,
  rest_schema.ItinerarySegment head,
) {
  final lines = <GeoJsonGeometry>[];
  final slope = <rest_schema.SlopeInfo>[];
  final speed = <rest_schema.SpeedInfo>[];
  final surface = <rest_schema.SurfaceInfo>[];
  final wayType = <rest_schema.WayTypeInfo>[];
  final trailDifficulty = <rest_schema.TrailDifficultyInfo>[];
  // `null` until a member states its road access, so the group tells
  // unanalysed from analysed.
  List<rest_schema.RoadAccessInfo>? roadAccess;
  var figures = const _Figures();
  // The count of positions the members before this one hold, which its
  // indexes are moved on by.
  var offset = 0;
  for (final member in members) {
    var positions = 0;
    for (final line in linesOf(member.geojson)) {
      lines.add(GeoJsonLineString(line));
      positions += line.length;
    }
    for (final range in member.slope_info ?? const <rest_schema.SlopeInfo>[]) {
      slope.add(
        rest_schema.SlopeInfo(
          from_index: range.from_index + offset,
          to_index: range.to_index + offset,
          value: range.value,
        ),
      );
    }
    for (final range in member.speed_info ?? const <rest_schema.SpeedInfo>[]) {
      speed.add(
        rest_schema.SpeedInfo(
          from_index: range.from_index + offset,
          to_index: range.to_index + offset,
          value: range.value,
        ),
      );
    }
    for (final range
        in member.surface_info ?? const <rest_schema.SurfaceInfo>[]) {
      surface.add(
        rest_schema.SurfaceInfo(
          from_index: range.from_index + offset,
          to_index: range.to_index + offset,
          value: range.value,
        ),
      );
    }
    for (final range
        in member.way_type_info ?? const <rest_schema.WayTypeInfo>[]) {
      wayType.add(
        rest_schema.WayTypeInfo(
          from_index: range.from_index + offset,
          to_index: range.to_index + offset,
          value: range.value,
        ),
      );
    }
    for (final range
        in member.trail_difficulty_info ??
            const <rest_schema.TrailDifficultyInfo>[]) {
      trailDifficulty.add(
        rest_schema.TrailDifficultyInfo(
          from_index: range.from_index + offset,
          to_index: range.to_index + offset,
          value: range.value,
        ),
      );
    }
    if (member.road_access_info case final stated?) {
      final held = roadAccess ?? <rest_schema.RoadAccessInfo>[];
      for (final range in stated) {
        held.add(
          rest_schema.RoadAccessInfo(
            from_index: range.from_index + offset,
            to_index: range.to_index + offset,
            values: range.values,
          ),
        );
      }
      roadAccess = held;
    }
    offset += positions;
    figures = figures.including(member);
  }
  return rest_schema.ItinerarySegment(
    altitude_max: figures.altitudeMax,
    altitude_min: figures.altitudeMin,
    ascent: figures.ascent,
    color: group.color,
    created_at: group.created_at,
    created_by: group.created_by,
    descent: figures.descent,
    description: null,
    distance: figures.distance,
    duration: figures.duration,
    geojson: GeoJsonGeometryCollection(lines),
    gradient_max: figures.gradientMax,
    gradient_min: figures.gradientMin,
    group_id: group.id,
    id: '$segmentGroupIdPrefix${group.id}',
    itinerary_id: group.itinerary_id,
    mode: head.mode,
    name: group.name,
    position: head.position,
    revision: group.revision,
    road_access_info: roadAccess,
    slope_info: slope,
    speed: group.speed,
    speed_info: speed,
    start_at: head.start_at,
    steps: const [],
    surface_info: surface,
    trail_difficulty_info: trailDifficulty,
    way_type_info: wayType,
  );
}

/// The figures a group folds from its members, each `null` until one states
/// it.
final class _Figures {
  const _Figures({
    this.altitudeMax,
    this.altitudeMin,
    this.ascent,
    this.descent,
    this.distance,
    this.duration,
    this.gradientMax,
    this.gradientMin,
  });

  final int? altitudeMax;
  final int? altitudeMin;
  final int? ascent;
  final int? descent;
  final double? distance;
  final double? duration;
  final double? gradientMax;
  final double? gradientMin;

  /// These figures with [member]'s folded in.
  _Figures including(rest_schema.ItinerarySegment member) => _Figures(
    altitudeMax: _fold(altitudeMax, member.altitude_max, math.max),
    altitudeMin: _fold(altitudeMin, member.altitude_min, math.min),
    ascent: _fold(ascent, member.ascent, (a, b) => a + b),
    descent: _fold(descent, member.descent, (a, b) => a + b),
    distance: _fold(distance, member.distance, (a, b) => a + b),
    duration: _fold(duration, member.duration, (a, b) => a + b),
    gradientMax: _fold(gradientMax, member.gradient_max, math.max),
    gradientMin: _fold(gradientMin, member.gradient_min, math.min),
  );
}

/// [held] and [stated] combined by [combine], either left out where it is
/// `null`, and `null` where both are.
T? _fold<T extends Object>(T? held, T? stated, T Function(T, T) combine) {
  if (held == null) return stated;
  if (stated == null) return held;
  return combine(held, stated);
}
