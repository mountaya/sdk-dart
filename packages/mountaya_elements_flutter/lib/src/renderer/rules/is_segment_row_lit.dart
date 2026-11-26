import 'package:mountaya_geo/mountaya_geo.dart';

/// Whether a segment table lights [row] (`map.profile.table-rows`): where the reader points at
/// it, its key being [pointed], and where it stands for the leg the app names, [highlighted], or,
/// while the app names none, for the leg the map's own cursor is over, [hovered], a collapsed
/// group's row standing for each of its members.
///
/// A row the app names is lit in place of the one the map's cursor would light, whatever leg the
/// cursor is over.
bool isSegmentRowLit(
  ItinerarySegmentRow row, {
  String? pointed,
  String? highlighted,
  String? hovered,
}) => row.key == pointed || rowStandsFor(row, highlighted ?? hovered);
