import '../contracts/profile_span.dart';
import 'stretch_at.dart';

/// The row of [rows] a profile's cursor [distance] meters from the
/// itinerary's start stands in (`geo.profile.row-match`): the one whose span
/// holds the distance as `stretchAt` reads a stretch, so the later of two rows
/// holds the meter they share, the last meter of a row nothing follows stays
/// in that row, and a row of no length holds nothing.
///
/// The row the map lights and the stretch a hover card names are then one
/// answer. The row is answered as given, `null` in none.
R? rowAt<R extends ProfileSpan<R>>(List<R> rows, double distance) {
  final spans = [
    for (final (index, row) in rows.indexed) _RowSpan(row.from, row.to, index),
  ];
  final span = stretchAt(spans, distance);
  return span == null ? null : rows[span.index];
}

/// A row's span with its place in the list, so the stretch the cursor reads
/// names the row as it was given.
final class _RowSpan implements ProfileSpan<_RowSpan> {
  const _RowSpan(this.from, this.to, this.index);

  @override
  final double from;

  @override
  final double to;

  final int index;

  @override
  _RowSpan spanning(double from, double to) => _RowSpan(from, to, index);
}
