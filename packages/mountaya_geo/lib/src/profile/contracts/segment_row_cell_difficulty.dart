import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import 'segment_row_cell.dart';
import 'segment_table_column.dart';

/// The leg's difficulty as the itinerary writes it, never translated, in a
/// segment table's `difficulty` column.
final class SegmentRowCellDifficulty extends SegmentRowCell {
  /// The cell stating [text].
  const SegmentRowCellDifficulty(this.text);

  /// The difficulty, as written.
  final rest_schema.TrailDifficultyType? text;

  @override
  SegmentTableColumn get column => SegmentTableColumn.difficulty;

  @override
  bool operator ==(Object other) =>
      other is SegmentRowCellDifficulty && other.text == text;

  @override
  int get hashCode => Object.hash(column, text);

  @override
  String toString() => 'SegmentRowCellDifficulty($text)';
}
