import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/engines/map_engine.dart';
import '../engines/panel_row_cache.dart';
import '../rules/scope_word.dart';
import '../rules/token_color.dart';
import 'glyph.dart';
import 'map_state_builder.dart';
import 'mountaya_scope.dart';
import 'panel_heading.dart';
import 'panel_row.dart';
import 'panel_surface.dart';

/// The side of a row's marks, in logical pixels.
const double _markSize = 14;

/// The panel that toggles what a map's points of interest show, one concept at
/// a time, Geo's `poiPanelRows`.
///
/// ```dart
/// PoiPanel(map: map, showsAllToggle: true)
/// ```
///
/// The unit is the catalogue's key, a map concept a fill and the label over
/// it may both draw, so a toggle never hides one and leaves the other
/// floating. Its rows are what [map] draws at the points-of-interest rank, so
/// a catalogue that gains a concept gains a row, and a map drawing no point
/// of interest shows no panel at all. [keys] curates them, a row per key it
/// lists that is drawn, in its own order; [groups], which supersede [keys], a
/// row per concept of the app's own, driving the drawn keys it names. A key's
/// row is labelled from [labels], else by the key.
///
/// A row is on while any key it drives is shown, read off the map as it
/// changes, whoever changed it; [activeGroups] holds the groups the app keeps
/// on itself, which the rows then read instead. A press shows or hides the
/// row's keys on the map, unless the app hands a handler in its place,
/// [onToggled] for a key's row and [onGroupToggled] for a group's, told the
/// row and the state it asks for. [showsAllToggle] adds a row over them all,
/// on while any row is, its press handed to [onAllToggled] where the app
/// hands one. Below [minZoom], the zoom the overlay draws from, it says the
/// overlay draws nothing yet, never at it. It draws again as the zoom crosses
/// that floor and never once per zoom frame, and a redraw that changes no row
/// draws no row again.
///
/// Its words are the scope's `pois` section, each replaced by [strings]
/// where it names the word's path.
final class PoiPanel extends StatelessWidget {
  /// The points-of-interest picker of [map].
  const PoiPanel({
    super.key,
    this.map,
    this.keys,
    this.groups,
    this.activeGroups,
    this.labels = const {},
    this.minZoom,
    this.showsAllToggle = false,
    this.onToggled,
    this.onGroupToggled,
    this.onAllToggled,
    this.strings,
  });

  /// The map whose points of interest the panel toggles, or `null` for none,
  /// which offers no row.
  final MapEngine? map;

  /// The catalogue's keys a row is offered for, in their order, or `null`
  /// for every one drawn.
  final List<String>? keys;

  /// The app's own concepts, each a row, superseding [keys], or `null` for
  /// none.
  final List<PoiPanelGroup>? groups;

  /// The groups the app holds on itself, or `null` for the rows to read the
  /// map.
  final List<String>? activeGroups;

  /// Each key's label, the key itself where it states none.
  final Map<String, String> labels;

  /// The zoom the overlay draws from, below which the panel says it draws
  /// nothing, or `null` for none.
  final double? minZoom;

  /// Whether a row over them all stands above them.
  final bool showsAllToggle;

  /// Called with a key's row and the state it asks for, in place of the map,
  /// where the app hands one.
  final void Function(String key, bool visible)? onToggled;

  /// Called with a group's row and the state it asks for, in place of the map,
  /// where the app hands one.
  final void Function(String group, bool visible)? onGroupToggled;

  /// Called with the state the row over them all asks for, in place of the map,
  /// where the app hands one.
  final void Function(bool visible)? onAllToggled;

  /// Words replacing the scope's, keyed by their path, `pois.categories`.
  final Map<String, String>? strings;

  @override
  Widget build(BuildContext context) => _PoiPanelBody(panel: this);

  /// What the panel offers over [map]: the keys it draws at the
  /// points-of-interest rank and whether each is shown.
  PoiPanelRows _offer() {
    final drawn = map;
    return poiPanelRows(
      drawn?.drawnLayerKeys(rank: LayerRank.poi.rank) ?? const [],
      (key) => drawn?.isKeyVisible(key) ?? true,
      keys: keys,
      groups: groups,
      activeGroups: activeGroups,
      labels: labels,
    );
  }

  /// A press on [row] asking for it to be [visible]: the app's handler
  /// where it hands one, each of the row's keys shown or hidden otherwise.
  void _toggle(PoiPanelRow row, bool visible) {
    final handler = groups != null ? onGroupToggled : onToggled;
    if (handler != null) {
      handler(row.id, visible);
      return;
    }
    for (final key in row.keys) {
      map?.setKeyVisibility(key, visible: visible);
    }
  }

  /// A press on the row over them all asking for every row to be [visible].
  void _toggleAll(bool visible, List<PoiPanelRow> rows) {
    if (onAllToggled case final handler?) {
      handler(visible);
      return;
    }
    for (final row in rows) {
      for (final key in row.keys) {
        map?.setKeyVisibility(key, visible: visible);
      }
    }
  }
}

/// What the row over them all is kept under, beside the rows kept under their ids.
const Object _allRow = #all;

/// The panel as it draws: it reads of the map the rows it offers and whether the zoom stands below
/// the overlay's, so it draws again where either changes and never once per zoom frame
/// (`zoom-threshold`), and it keeps each row it drew, so a redraw that changes no row draws none
/// again (`panel-rows`).
final class _PoiPanelBody extends StatefulWidget {
  const _PoiPanelBody({required this.panel});

  final PoiPanel panel;

  @override
  State<_PoiPanelBody> createState() => _PoiPanelBodyState();
}

final class _PoiPanelBodyState extends State<_PoiPanelBody> {
  final PanelRowCache _rows = PanelRowCache();

  /// The offer the panel drew last, which a press reads.
  PoiPanelRows? _drawn;

  @override
  Widget build(BuildContext context) {
    final panel = widget.panel;
    return MapStateBuilder<({bool isNoted, PoiPanelRows offer})>(
      map: panel.map,
      select: (state) => (
        isNoted: !(state.camera.zoom >= poiPanelNoteZoom(panel.minZoom)),
        offer: panel._offer(),
      ),
      builder: (context, read) {
        final offer = read?.offer ?? panel._offer();
        _drawn = offer;
        if (offer.rows.isEmpty) return const SizedBox.shrink();
        final set = MountayaScope.of(context).controlGlyphs;
        final dimmed = tokenColor(
          MountayaScope.tokensOf(context).dimmed,
          MountayaScope.schemeOf(context),
        );
        final all = scopeWord(context, 'pois.displayOnMap', panel.strings);
        _rows.retain({_allRow, for (final row in offer.rows) row.id});
        return PanelSurface(
          title: scopeWord(context, 'controls.pois', panel.strings),
          children: [
            if (panel.showsAllToggle)
              _rows.row(
                _allRow,
                (label: all, isChecked: offer.isAnyVisible, set: set),
                () => PanelRow(
                  label: all,
                  isChecked: offer.isAnyVisible,
                  onTap: _toggleAll,
                  accessory: (ink) => offer.isAnyVisible
                      ? Glyph(
                          name: 'check',
                          set: set,
                          size: _markSize,
                          color: ink,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            if (read?.isNoted ?? false)
              Row(
                children: [
                  Glyph(name: 'info', set: set, size: _markSize, color: dimmed),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      scopeWord(context, 'pois.zoomWarning', panel.strings),
                      style: TextStyle(color: dimmed, fontSize: 12),
                    ),
                  ),
                ],
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                PanelHeading(
                  text: scopeWord(context, 'pois.categories', panel.strings),
                ),
                for (final row in offer.rows)
                  _rows.row(
                    row.id,
                    (row: row, set: set),
                    () => PanelRow(
                      key: ValueKey(row.id),
                      label: row.label,
                      isChecked: row.isVisible,
                      onTap: () => _toggle(row.id),
                      accessory: (ink) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (row.glyph case final glyph?)
                            Glyph(
                              name: glyph,
                              set: set,
                              size: _markSize,
                              color: ink,
                            ),
                          if (row.glyph != null && row.isVisible)
                            const SizedBox(width: 4),
                          if (row.isVisible)
                            Glyph(
                              name: 'check',
                              set: set,
                              size: _markSize,
                              color: ink,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// A press on the row of [id] as the panel drew it last, asking for its opposite.
  void _toggle(String id) {
    for (final row in _drawn?.rows ?? const <PoiPanelRow>[]) {
      if (row.id == id) widget.panel._toggle(row, !row.isVisible);
    }
  }

  /// A press on the row over them all as the panel drew it last, asking for its opposite.
  void _toggleAll() {
    if (_drawn case final offer?) {
      widget.panel._toggleAll(!offer.isAnyVisible, offer.rows);
    }
  }
}
