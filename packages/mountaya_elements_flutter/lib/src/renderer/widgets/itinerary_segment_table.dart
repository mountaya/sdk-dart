import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/contracts/cursor_marker_point.dart';
import '../../map/contracts/map_event.dart';
import '../../map/engines/map_engine.dart';
import '../engines/itinerary_reading.dart';
import '../engines/map_link.dart';
import '../rules/is_segment_row_lit.dart';
import '../rules/token_color.dart';
import 'itinerary_sparkline.dart';
import 'mountaya_scope.dart';
import 'pointed_row.dart';

/// An itinerary's legs as a roadbook: a row per leg in chain order, each stating, column by
/// column, its name, the whole itinerary's sparkline with its own leg lit, its length over the
/// running distance, its climb and loss over the running climb, and, as the app asks, its
/// altitude band, its duration and its difficulty, each cell Geo's `segmentRowCell`.
///
/// ```dart
/// ItinerarySegmentTable(cache: itineraries, itineraryId: 'itin_abc', map: map)
/// ```
///
/// It reads the itinerary as `ItineraryProfile` does, through [engine] or through an engine of its
/// own over [cache], a chain the app states, [legs], standing in for the itinerary's own and being
/// its curve. A row a reader points at, a tap on it or a pointer over it, is lit, and on [map] its
/// stretch of the series is lit on the emphasis slot in [emphasisColor], with a marker at its end
/// under [markerId] in [markerColor], both taken down as the pointer leaves, a second tap lets it
/// go, or the table goes. [onHover] takes the map over, as in both native SDKs: it is handed the
/// row pointed at, or `null` as it is let go, and the table writes nothing to the map. Pointing
/// where the table already points tells nothing again. A leg the pointer hovers on [map] lights
/// its row, a collapsed group's row standing for each of its members, and pins nothing;
/// [highlighted] lights the row a segment id names, its own or a member's, in place of the one the
/// map's hover would light (`map.profile.table-rows`), and a tap hands the row's id to
/// [onSegmentTap]. A table not
/// [enabled] draws its rows and lets go of the row it pointed at, and nothing in it is pressed or
/// pointed at. Each failure to read is handed to [onError] once.
///
/// Each row is the platform's touch target high, 48 density-independent pixels on Android and 44
/// points on iOS, and a hardware keyboard presses it as a tap does, Tab moving the focus onto it
/// and Enter or Space pressing it. Pointing at a row draws that row again, and the one it left,
/// and no other.
///
/// Its words are the scope's `table` section, each replaced by [strings] where it names the word's
/// path, its figures written in [units], the scope's locale in metric unless the app hands others,
/// and its colours the scope's tokens.
final class ItinerarySegmentTable extends StatefulWidget {
  /// The roadbook of [itineraryId] read through [cache] on [surface], with an engine of the table's
  /// own that it builds, asks again as the question changes and closes as it goes.
  ///
  /// [ItinerarySegmentTable.engine] renders the app's engine instead.
  const ItinerarySegmentTable({
    super.key,
    required ItineraryResourceCache this.cache,
    this.itineraryId,
    this.surface,
    this.legs,
    this.map,
    this.units,
    this.columns = defaultSegmentTableColumns,
    this.highlighted,
    this.emphasisColor,
    this.markerId = segmentTableCursorMarkerId,
    this.markerColor,
    this.enabled = true,
    this.onHover,
    this.onSegmentTap,
    this.onError,
    this.strings,
  }) : engine = null;

  /// The roadbook of the itinerary the app's [engine] reads, which the table never closes.
  ///
  /// Where Swift and Kotlin overload one initializer on the engine and on the cache, Dart has
  /// two constructors, so a table handed neither or both does not compile.
  const ItinerarySegmentTable.engine({
    super.key,
    required ItineraryResourceEngine this.engine,
    this.legs,
    this.map,
    this.units,
    this.columns = defaultSegmentTableColumns,
    this.highlighted,
    this.emphasisColor,
    this.markerId = segmentTableCursorMarkerId,
    this.markerColor,
    this.enabled = true,
    this.onHover,
    this.onSegmentTap,
    this.onError,
    this.strings,
  }) : cache = null,
       itineraryId = null,
       surface = null;

  /// The app's engine reading the itinerary, which the table never closes, as
  /// [ItinerarySegmentTable.engine] takes it; `null` where the table reads through [cache].
  final ItineraryResourceEngine? engine;

  /// The answers the elements reading through one client share, which the table reads [itineraryId]
  /// through with an engine of its own; `null` where it renders the app's [engine].
  final ItineraryResourceCache? cache;

  /// The itinerary read through [cache], `null` or empty for none.
  final String? itineraryId;

  /// The surface the itinerary is read on through [cache], the published one where `null`.
  final rest_schema.ReadSurface? surface;

  /// A chain of legs the app states, standing in for the itinerary's own.
  final List<ItineraryLeg>? legs;

  /// The map a row pointed at is lit on, or `null` for none.
  final MapEngine? map;

  /// The units every figure is written in, the scope's locale in metric where `null`.
  final UnitPreferences? units;

  /// The columns, in order.
  final List<SegmentTableColumn> columns;

  /// A segment id whose row is lit, in place of the one a leg hovered on [map] lights, `null` for
  /// none.
  final String? highlighted;

  /// The colour the map's emphasis slot lights a leg in, `#rrggbb`, the slot's own where `null`.
  final String? emphasisColor;

  /// The id the row's marker is pinned under on [map].
  final String markerId;

  /// The colour of the row's marker, `#rrggbb`, the map's accent where `null`.
  final String? markerColor;

  /// Whether a row may be pressed and pointed at.
  final bool enabled;

  /// Called with the row pointed at, or `null` as it is let go, in place of the map's
  /// writes.
  final ValueChanged<ItinerarySegmentRow?>? onHover;

  /// Called with the id of the leg whose row is tapped.
  final ValueChanged<String>? onSegmentTap;

  /// Called with each failure to read the itinerary, once.
  final ValueChanged<Object>? onError;

  /// Words replacing the scope's, keyed by their path, `table.segment`.
  final Map<String, String>? strings;

  @override
  State<ItinerarySegmentTable> createState() => _ItinerarySegmentTableState();
}

final class _ItinerarySegmentTableState extends State<ItinerarySegmentTable> {
  /// The key of the row pointed at, which each row reads to draw itself again alone.
  final ValueNotifier<String?> _pointed = ValueNotifier(null);
  ItineraryReading? _reading;
  MapLink? _link;

  /// The id of the leg the pointer hovers on the map, `null` for none.
  String? _hovered;
  StreamSubscription<MapEvent>? _hovers;

  @override
  void initState() {
    super.initState();
    _reading = ItineraryReading(
      engine: widget.engine,
      cache: widget.cache,
      itineraryId: widget.itineraryId,
      surface: widget.surface,
      onError: widget.onError,
    );
    _link = MapLink(widget.markerId);
    _hearHovers(widget.map);
  }

  /// Hears which leg the pointer hovers on [map], none where it is `null`, in place of the map
  /// heard before.
  void _hearHovers(MapEngine? map) {
    unawaited(_hovers?.cancel());
    _hovers = map?.events().listen((event) {
      if (event is! MapEventFeatureHover) return;
      final hovered = hoveredItinerary([
        for (final feature in event.features) feature.properties,
      ]).segmentId;
      if (hovered == _hovered || !mounted) return;
      setState(() => _hovered = hovered);
    });
  }

  @override
  void didUpdateWidget(ItinerarySegmentTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reading = _reading;
    reading?.onError = widget.onError;
    final asked =
        reading?.update(
          engine: widget.engine,
          cache: widget.cache,
          itineraryId: widget.itineraryId,
          surface: widget.surface,
        ) ??
        false;
    if (asked ||
        !identical(oldWidget.map, widget.map) ||
        oldWidget.markerId != widget.markerId) {
      if (oldWidget.map case final map?) _link?.release(map, map);
      _link = MapLink(widget.markerId);
      _pointed.value = null;
    }
    if (!identical(oldWidget.map, widget.map)) {
      _hovered = null;
      _hearHovers(widget.map);
    }
    if (oldWidget.enabled && !widget.enabled) {
      // A table turned off lets go of its row once the frame is built: its handler is the app's,
      // and is never told during a build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _point(null);
      });
    }
  }

  @override
  void dispose() {
    unawaited(_hovers?.cancel());
    _hovers = null;
    if (widget.map case final map?) _link?.release(map, map);
    _reading?.close();
    _pointed.dispose();
    super.dispose();
  }

  /// Points at [row], or at none, and tells it: [ItinerarySegmentTable.onHover] where the app
  /// hands it, the map otherwise.
  void _point(ItinerarySegmentRow? row) {
    final link = _link;
    if (link == null || !link.point(row?.key, isEnabled: widget.enabled)) {
      return;
    }
    _pointed.value = row?.key;
    if (widget.onHover case final onHover?) {
      onHover(row);
      return;
    }
    if ((widget.map, _reading?.drawing) case (final map?, final drawing?)) {
      link.write(
        drawing.segmentTarget(row),
        map,
        map,
        markerColor: widget.markerColor,
        emphasisColor: widget.emphasisColor,
      );
    }
  }

  /// A tap on [row], or its activation by a keyboard or an assistive technology: it points at the
  /// row, or at none where it was pointed at, and hands the row's id on.
  void _tap(ItinerarySegmentRow row) {
    _point(_link?.pointed == row.key ? null : row);
    widget.onSegmentTap?.call(row.id);
  }

  /// A hovering pointer coming over [row], or leaving it, which lets go only of the row it left.
  void _hover(ItinerarySegmentRow row, bool isOver) {
    // A row that goes while pointed at lets go once the frame is built, the table perhaps gone
    // with it.
    if (!mounted) return;
    if (isOver) {
      _point(row);
    } else if (_link?.pointed == row.key) {
      _point(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reading = _reading;
    if (reading == null) return const SizedBox.shrink();
    final scope = MountayaScope.of(context);
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    String word(String path) => widget.strings?[path] ?? scope.word(path);
    final units = widget.units ?? UnitPreferences(language: scope.locale);
    final base = DefaultTextStyle.of(
      context,
    ).style.copyWith(color: tokenColor(tokens.panelFg, scheme), fontSize: 14);
    final dimmed = tokenColor(tokens.dimmed, scheme);
    return Semantics(
      label: word('table.title'),
      container: true,
      child: DefaultTextStyle(
        style: base,
        child: ValueListenableBuilder<ItineraryResource>(
          valueListenable: reading.resources,
          builder: (context, resource, _) {
            final drawing = reading.drawingOf(resource, widget.legs);
            if (drawing.rows.isEmpty) {
              return Text(
                word(reading.isResolving ? 'table.loading' : 'table.empty'),
                style: base.copyWith(fontSize: 13, color: dimmed),
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        for (final column in widget.columns)
                          Expanded(
                            child: Text(
                              word('table.${column.id}'),
                              style: base.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: dimmed,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                for (final row in drawing.rows)
                  PointedRow(
                    key: ValueKey(row.key),
                    rowKey: row.key,
                    pointed: _pointed,
                    isHighlighted: isSegmentRowLit(
                      row,
                      highlighted: widget.highlighted,
                      hovered: _hovered,
                    ),
                    enabled: widget.enabled,
                    onTap: () => _tap(row),
                    onHover: (isOver) => _hover(row, isOver),
                    child: _SegmentCells(
                      row: row,
                      series: drawing.series,
                      columns: widget.columns,
                      units: units,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One leg's cells, side by side, each as its column states it.
final class _SegmentCells extends StatelessWidget {
  const _SegmentCells({
    required this.row,
    required this.series,
    required this.columns,
    required this.units,
  });

  final ItinerarySegmentRow row;
  final ElevationSeries series;
  final List<SegmentTableColumn> columns;
  final UnitPreferences units;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final column in columns)
        Expanded(
          child: _SegmentCell(
            cell: segmentRowCell(row, column),
            series: series,
            units: units,
          ),
        ),
    ],
  );
}

/// One cell of a segment table's row, as its column states it: a sparkline, or its own figure
/// over the running one.
final class _SegmentCell extends StatelessWidget {
  const _SegmentCell({
    required this.cell,
    required this.series,
    required this.units,
  });

  /// What the cell states.
  final SegmentRowCell cell;

  /// The series a sparkline is drawn from.
  final ElevationSeries series;

  /// The units the figures are written in.
  final UnitPreferences units;

  @override
  Widget build(BuildContext context) {
    final cell = this.cell;
    if (cell case SegmentRowCellProfile(:final lit, :final color)) {
      return SizedBox(
        height: 24,
        child: ItinerarySparkline(series: series, lit: lit, color: color),
      );
    }
    final lines = _segmentCellText(cell, units);
    final style = DefaultTextStyle.of(context).style;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lines.isEmpty ? '' : lines.first,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: cell is SegmentRowCellSegment
              ? style.copyWith(fontWeight: FontWeight.w600)
              : style.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
        ),
        for (final total in lines.skip(1))
          Opacity(
            opacity: 0.6,
            child: Text(
              total,
              style: style.copyWith(
                fontSize: 10,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}

/// What a leg's [cell] writes, its own figure first and the running one under it where it has one,
/// in [units]: a band as the locale's range, a climb and a loss signed, and a difficulty as the
/// itinerary writes it.
///
/// A sparkline writes nothing.
List<String> _segmentCellText(
  SegmentRowCell cell,
  UnitPreferences units,
) => switch (cell) {
  SegmentRowCellSegment(:final name) => [name],
  SegmentRowCellProfile() => const [],
  SegmentRowCellDistance(:final leg, :final total) => [
    formatDistance(leg, units),
    if (total != null) formatDistance(total, units),
  ],
  SegmentRowCellElevation(:final ascent, :final descent, :final totalAscent) =>
    [
      [
        if (ascent != null) '+${formatElevation(ascent, units)}',
        if (descent != null) '-${formatElevation(descent, units)}',
      ].join(' '),
      if (totalAscent != null) '+${formatElevation(totalAscent, units)}',
    ],
  SegmentRowCellAltitude(:final band, :final single) => [
    if (band != null)
      formatAltitudeRange(band.min, band.max, units)
    else
      formatElevation(single, units),
  ],
  SegmentRowCellDuration(:final seconds) => [formatDuration(seconds, units)],
  SegmentRowCellDifficulty(:final text) => [text?.value ?? ''],
  _ => const [],
};
