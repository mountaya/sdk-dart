import 'package:flutter/widgets.dart';

/// The rows a panel drew last, each kept under its key with the values it was drawn from, so a
/// redraw of the panel that hands a row equal values hands back the very widget it built, which
/// Flutter does not build again.
///
/// A panel redraws for a zoom note, a sibling's press and its host's own redraw, and a row none of
/// them changed is not redrawn (`panel-rows`). A kept row keeps the handlers it was built with, so
/// a handler reads what it acts on, the panel's widget and its last offer, when it is called
/// rather than when the row is built, and every value a row draws from, its words and its glyphs
/// included, is among the values it is kept with.
final class PanelRowCache {
  final Map<Object, ({Object? values, Widget row})> _rows = {};

  /// How many rows the cache holds.
  int get length => _rows.length;

  /// The row under [key] drawn from [values]: the widget built for equal values last, or the one
  /// [build] builds now, kept for the next redraw.
  Widget row(Object key, Object? values, Widget Function() build) {
    if (_rows[key] case (:final row, values: final held) when held == values) {
      return row;
    }
    final built = build();
    _rows[key] = (values: values, row: built);
    return built;
  }

  /// Keeps the rows under [keys] alone, letting go of every row the panel no longer draws.
  void retain(Set<Object> keys) {
    _rows.removeWhere((key, _) => !keys.contains(key));
  }
}
