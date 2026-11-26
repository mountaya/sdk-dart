import 'package:meta/meta.dart';

import 'poi_panel_row.dart';

/// What a points-of-interest picker offers (`geo.layers.poi-rows`): its rows,
/// in order, and whether its master row, which turns the whole overlay on and
/// off, is on.
///
/// Two are equal where both members are, the rows compared in order.
@immutable
final class PoiPanelRows {
  /// The picker's [rows], which it holds as given, its master row on where
  /// [isAnyVisible] says so.
  PoiPanelRows({required List<PoiPanelRow> rows, required this.isAnyVisible})
    : rows = List.unmodifiable(rows);

  /// The picker's rows, in order.
  ///
  /// None where nothing is drawn, and the picker then shows nothing.
  final List<PoiPanelRow> rows;

  /// Whether the master row is on: while any row is.
  final bool isAnyVisible;

  @override
  bool operator ==(Object other) {
    if (other is! PoiPanelRows ||
        other.isAnyVisible != isAnyVisible ||
        other.rows.length != rows.length) {
      return false;
    }
    for (var index = 0; index < rows.length; index++) {
      if (other.rows[index] != rows[index]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(rows), isAnyVisible);

  @override
  String toString() => 'PoiPanelRows(rows: $rows, isAnyVisible: $isAnyVisible)';
}
