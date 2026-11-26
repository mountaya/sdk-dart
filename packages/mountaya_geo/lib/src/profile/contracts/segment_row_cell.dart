import 'package:meta/meta.dart';

import 'segment_table_column.dart';

/// What one cell of a segment row states (`geo.profile.segment-table-cells`),
/// as a model before any of it is written: meters and seconds, a loss stated
/// positive as the wire states it, and `null` where the row has no figure.
///
/// The family is the seven columns' cells and no other, each in a file of its
/// own; two are equal where they stand in one column stating the same, numbers
/// as the same number and texts as written.
@immutable
abstract base class SegmentRowCell {
  /// The constructor each kind of the family calls.
  const SegmentRowCell();

  /// The column the cell stands in.
  SegmentTableColumn get column;
}
