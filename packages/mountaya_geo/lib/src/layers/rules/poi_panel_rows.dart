import '../contracts/poi_panel_group.dart';
import '../contracts/poi_panel_row.dart';
import '../contracts/poi_panel_rows.dart';

/// What a points-of-interest picker offers over the keys [drawn] at the
/// points-of-interest rank, in the order drawn (`geo.layers.poi-rows`).
///
/// A row is offered for what is drawn alone: a curated key whose concept is
/// not drawn would be a toggle that changes nothing. With no curation, a row
/// stands per drawn key; [keys] curates them, a row per key it lists that is
/// drawn, in its own order; and [groups], which supersede [keys], a row per
/// group with a key drawn, driving its drawn keys alone, so a concept survives
/// a layer behind it the catalogue lacks. A row is on while any key it drives
/// is shown, as [isKeyVisible] answers it, or, where the app holds the groups'
/// state itself in [activeGroups], while it holds the group on. A key's row is
/// labelled from [labels], else by the key itself.
///
/// The master row reads the rows, never a word of its own, so it is on while
/// any row is and can never say the overlay is off with a row under it on.
/// Keys and ids are compared exactly.
PoiPanelRows poiPanelRows(
  List<String> drawn,
  bool Function(String key) isKeyVisible, {
  List<String>? keys,
  List<PoiPanelGroup>? groups,
  List<String>? activeGroups,
  Map<String, String> labels = const {},
}) {
  final List<PoiPanelRow> rows;
  if (groups != null) {
    rows = [
      for (final group in groups)
        if (group.keys.where(drawn.contains).toList() case final driven
            when driven.isNotEmpty)
          PoiPanelRow(
            id: group.id,
            label: group.label,
            glyph: group.glyph,
            keys: driven,
            isVisible: activeGroups == null
                ? driven.any(isKeyVisible)
                : activeGroups.contains(group.id),
          ),
    ];
  } else {
    rows = [
      for (final key in keys?.where(drawn.contains) ?? drawn)
        PoiPanelRow(
          id: key,
          label: labels[key] ?? key,
          keys: [key],
          isVisible: isKeyVisible(key),
        ),
    ];
  }
  return PoiPanelRows(
    rows: rows,
    isAnyVisible: rows.any((row) => row.isVisible),
  );
}

/// The zoom below which a points-of-interest picker notes that the overlay
/// draws nothing (`geo.layers.poi-rows`): the overlay's floor zoom, [minZoom],
/// and no zoom at all, negative infinity, where it states none or one that is
/// no number, so the note is never raised there.
///
/// The note stands while the camera's zoom is not at least this zoom: below
/// the floor, never at it, and at a zoom that is no number.
double poiPanelNoteZoom(double? minZoom) =>
    minZoom == null || minZoom.isNaN ? double.negativeInfinity : minZoom;
