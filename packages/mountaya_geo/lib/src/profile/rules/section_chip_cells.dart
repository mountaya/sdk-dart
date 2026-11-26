import '../contracts/itinerary_segment_row_metrics.dart';
import '../contracts/section_chip_cell.dart';
import '../contracts/section_chip_stat.dart';
import 'section_grade.dart';

/// What a section chip states where its caller names nothing, the
/// `defaultStats` `geo/profile-section-chips.json` declares: its leg's length
/// and climb, the two a reader compares two legs on.
const List<SectionChipStat> defaultSectionChipStats = [
  SectionChipStat.distance,
  SectionChipStat.ascent,
];

/// What a section chip under a profile states about its leg, [metrics], in the
/// order [stats] asks (`geo.profile.section-chips`): the leg's own length,
/// climb and loss, a loss stated positive as the wire states it, and its
/// average grade (`sectionGrade`).
///
/// A figure with no value takes no cell, so a leg of an itinerary with no
/// elevation states its length alone.
List<SectionChipCell> sectionChipCells(
  ItinerarySegmentRowMetrics metrics, {
  List<SectionChipStat> stats = defaultSectionChipStats,
}) => [
  for (final stat in stats)
    if (switch (stat) {
          SectionChipStat.distance => metrics.sectionDistance,
          SectionChipStat.ascent => metrics.sectionAscent,
          SectionChipStat.descent => metrics.sectionDescent,
          SectionChipStat.grade => sectionGrade(metrics),
        }
        case final value?)
      SectionChipCell(stat: stat, value: value),
];
