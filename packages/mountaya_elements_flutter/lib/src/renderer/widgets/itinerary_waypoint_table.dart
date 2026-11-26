import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/contracts/cursor_marker_point.dart';
import '../../map/engines/map_engine.dart';
import '../engines/itinerary_reading.dart';
import '../engines/map_link.dart';
import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import 'glyph.dart';
import 'itinerary_sparkline.dart';
import 'mountaya_scope.dart';
import 'pointed_row.dart';
import 'tap_target.dart';

/// An itinerary's places as a table: a row per pass of a place in itinerary order, a loop's
/// shared start and finish two rows, each stating, column by column, its glyph and name, the
/// sparkline with the stretch reaching it lit, its running distance, the climb and loss since the
/// place before, and, as the app asks, its altitude, its services, its cut-off and its fields, each
/// cell Geo's `waypointRowCell`.
///
/// ```dart
/// ItineraryWaypointTable(cache: itineraries, itineraryId: 'itin_abc', map: map)
/// ```
///
/// It reads the itinerary as `ItineraryProfile` does, through [engine] or through an engine of its
/// own over [cache]. Over its rows stand a chip per service its places offer, sorted by the
/// reader's name for it, and a row stays only where its place offers every service picked, as
/// Geo's `amenityFilter` decides; a chip toggles its service by `toggleAmenity`. The choice is the
/// app's where it hands [picked], and the table's own otherwise; either way [onPickedChanged] is
/// handed each choice a chip leaves. A cut-off and a `date` field are written only by
/// [formatCutoffAt], the time zone being the app's.
///
/// A row a reader points at, a tap on it or a pointer over it, is lit, and pins a marker on [map]
/// at its place under [markerId] in [markerColor], taken down as the pointer leaves, a second tap
/// lets it go, or the table goes. [onHover] takes the map over, as in both native SDKs: it is
/// handed the row pointed at, or `null` as it is let go, and the table writes nothing to the map.
/// Pointing where the table already points tells nothing again, and a tap hands the place's id to
/// [onWaypointTap]. A table not [enabled] draws its rows and chips and lets go of the row it
/// pointed at, and nothing in it is pressed or pointed at. Each failure to read is handed to
/// [onError] once.
///
/// Each row and each chip's hit area is the platform's touch target high, 48 density-independent
/// pixels on Android and 44 points on iOS, a chip drawn 32 logical pixels high inside it, and a
/// hardware keyboard presses each as a tap does, Tab moving the focus onto it and Enter or Space
/// pressing it. Pointing at a row draws that row again, and the one it left, and no other.
///
/// Its words are the scope's `table`, `profile` and `amenities` sections, each replaced by
/// [strings] where it names the word's path, its glyphs the scope's marker set, its figures written
/// in [units], the scope's locale in metric unless the app hands others, and its colours the
/// scope's tokens.
final class ItineraryWaypointTable extends StatefulWidget {
  /// The places of [itineraryId] read through [cache] on [surface], with an engine of the table's
  /// own that it builds, asks again as the question changes and closes as it goes.
  ///
  /// [ItineraryWaypointTable.engine] renders the app's engine instead.
  const ItineraryWaypointTable({
    super.key,
    required ItineraryResourceCache this.cache,
    this.itineraryId,
    this.surface,
    this.map,
    this.units,
    this.columns = defaultWaypointTableColumns,
    this.picked,
    this.markerId = waypointTableCursorMarkerId,
    this.markerColor,
    this.formatCutoffAt,
    this.enabled = true,
    this.onPickedChanged,
    this.onHover,
    this.onWaypointTap,
    this.onError,
    this.strings,
  }) : engine = null;

  /// The places of the itinerary the app's [engine] reads, which the table never closes.
  ///
  /// Where Swift and Kotlin overload one initializer on the engine and on the cache, Dart has
  /// two constructors, so a table handed neither or both does not compile.
  const ItineraryWaypointTable.engine({
    super.key,
    required ItineraryResourceEngine this.engine,
    this.map,
    this.units,
    this.columns = defaultWaypointTableColumns,
    this.picked,
    this.markerId = waypointTableCursorMarkerId,
    this.markerColor,
    this.formatCutoffAt,
    this.enabled = true,
    this.onPickedChanged,
    this.onHover,
    this.onWaypointTap,
    this.onError,
    this.strings,
  }) : cache = null,
       itineraryId = null,
       surface = null;

  /// The app's engine reading the itinerary, which the table never closes, as
  /// [ItineraryWaypointTable.engine] takes it; `null` where the table reads through [cache].
  final ItineraryResourceEngine? engine;

  /// The answers the elements reading through one client share, which the table reads [itineraryId]
  /// through with an engine of its own; `null` where it renders the app's [engine].
  final ItineraryResourceCache? cache;

  /// The itinerary read through [cache], `null` or empty for none.
  final String? itineraryId;

  /// The surface the itinerary is read on through [cache], the published one where `null`.
  final rest_schema.ReadSurface? surface;

  /// The map a row pointed at pins its marker on, or `null` for none.
  final MapEngine? map;

  /// The units every figure is written in, the scope's locale in metric where `null`.
  final UnitPreferences? units;

  /// The columns, in order.
  final List<WaypointTableColumn> columns;

  /// The services picked in the filter, held by the app where it hands them, the table's own
  /// where `null`; none picked shows every place.
  final List<rest_schema.WaypointAmenity>? picked;

  /// The id the row's marker is pinned under on [map].
  final String markerId;

  /// The colour of the row's marker, `#rrggbb`, the map's accent where `null`.
  final String? markerColor;

  /// Writes a cut-off's moment, and a `date` field's, the app's time zone being its own.
  final String Function(DateTime cutoffAt)? formatCutoffAt;

  /// Whether a row and a chip may be pressed, and a row pointed at.
  final bool enabled;

  /// Called with each choice of services a chip leaves.
  final ValueChanged<List<rest_schema.WaypointAmenity>>? onPickedChanged;

  /// Called with the row pointed at, or `null` as it is let go, in place of the map's
  /// writes.
  final ValueChanged<ItineraryWaypointRow?>? onHover;

  /// Called with the id of the place whose row is tapped.
  final ValueChanged<String>? onWaypointTap;

  /// Called with each failure to read the itinerary, once.
  final ValueChanged<Object>? onError;

  /// Words replacing the scope's, keyed by their path, `table.waypoint`.
  final Map<String, String>? strings;

  @override
  State<ItineraryWaypointTable> createState() => _ItineraryWaypointTableState();
}

final class _ItineraryWaypointTableState extends State<ItineraryWaypointTable> {
  /// The key of the row pointed at, which each row reads to draw itself again alone.
  final ValueNotifier<String?> _pointed = ValueNotifier(null);
  ItineraryReading? _reading;
  MapLink? _link;
  List<rest_schema.WaypointAmenity> _ownPicked = const [];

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
  }

  @override
  void didUpdateWidget(ItineraryWaypointTable oldWidget) {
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
    if (widget.map case final map?) _link?.release(map, map);
    _reading?.close();
    _pointed.dispose();
    super.dispose();
  }

  /// Points at [row], or at none, and tells it: [ItineraryWaypointTable.onHover] where the app
  /// hands it, the map's marker at its place otherwise.
  void _point(ItineraryWaypointRow? row) {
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
        drawing.waypointTarget(row),
        map,
        map,
        markerColor: widget.markerColor,
      );
    }
  }

  /// A tap on [row], or its activation by a keyboard or an assistive technology: it points at the
  /// row, or at none where it was pointed at, and hands the place's id on.
  void _tap(ItineraryWaypointRow row) {
    _point(_link?.pointed == row.key ? null : row);
    widget.onWaypointTap?.call(row.place.placement.id);
  }

  /// A hovering pointer coming over [row], or leaving it, which lets go only of the row it left.
  void _hover(ItineraryWaypointRow row, bool isOver) {
    // A row that goes while pointed at lets go once the frame is built, the table perhaps gone
    // with it.
    if (!mounted) return;
    if (isOver) {
      _point(row);
    } else if (_link?.pointed == row.key) {
      _point(null);
    }
  }

  /// Toggles [amenity] in the choice, at its end where it was not picked, writing the table's own
  /// choice where the app holds none, and hands the choice on.
  void _press(
    rest_schema.WaypointAmenity amenity,
    List<rest_schema.WaypointAmenity> choice,
  ) {
    final next = toggleAmenity(choice, amenity);
    if (widget.picked == null) setState(() => _ownPicked = next);
    widget.onPickedChanged?.call(next);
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
    final target = touchTarget(defaultTargetPlatform);
    return Semantics(
      label: word('table.waypointTitle'),
      container: true,
      child: DefaultTextStyle(
        style: base,
        child: ValueListenableBuilder<ItineraryResource>(
          valueListenable: reading.resources,
          builder: (context, resource, _) {
            final drawing = reading.drawingOf(resource);
            final rows = drawing.waypointRows;
            if (rows.isEmpty) {
              return Text(
                word(
                  reading.isResolving ? 'table.loading' : 'table.waypointEmpty',
                ),
                style: base.copyWith(fontSize: 13, color: dimmed),
              );
            }
            final choice = widget.picked ?? _ownPicked;
            final filter = amenityFilter(rows, choice, scope);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (filter.available.isNotEmpty)
                  Semantics(
                    label: word('table.amenityFilter'),
                    container: true,
                    // Each chip's hit area is the touch target high, which spaces the chips from
                    // the rows.
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final amenity in filter.available)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: _AmenityChip(
                                key: ValueKey(amenity.value),
                                label:
                                    widget
                                        .strings?['amenities.${amenity.value}'] ??
                                    amenityName(amenity, scope),
                                isPicked: choice.contains(amenity),
                                tokens: tokens,
                                scheme: scheme,
                                target: target,
                                enabled: widget.enabled,
                                onToggled: () => _press(amenity, choice),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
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
                if (filter.shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      word('table.waypointFilterEmpty'),
                      style: base.copyWith(fontSize: 13, color: dimmed),
                    ),
                  ),
                for (final row in filter.shown)
                  PointedRow(
                    key: ValueKey(row.key),
                    rowKey: row.key,
                    pointed: _pointed,
                    enabled: widget.enabled,
                    onTap: () => _tap(row),
                    onHover: (isOver) => _hover(row, isOver),
                    child: _WaypointCells(
                      row: row,
                      series: drawing.series,
                      columns: widget.columns,
                      units: units,
                      scope: scope,
                      word: word,
                      formatCutoffAt: widget.formatCutoffAt,
                      foreground: tokenColor(tokens.panelFg, scheme),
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

/// One service's chip over the table, toggled by a tap, read as selected while picked, drawn 32
/// logical pixels high inside a hit area the touch target across.
final class _AmenityChip extends StatelessWidget {
  const _AmenityChip({
    super.key,
    required this.label,
    required this.isPicked,
    required this.tokens,
    required this.scheme,
    required this.target,
    required this.enabled,
    required this.onToggled,
  });

  final String label;
  final bool isPicked;
  final ElementTokens tokens;
  final ThemeScheme scheme;
  final double target;
  final bool enabled;
  final VoidCallback onToggled;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    selected: isPicked,
    child: TapTarget(
      onTap: onToggled,
      enabled: enabled,
      minSize: Size(target, target),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: tokenColor(isPicked ? tokens.accent : tokens.panelBg, scheme),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokenColor(tokens.panelBorder, scheme)),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: DefaultTextStyle.of(context).style.copyWith(
              fontSize: 12,
              color: isPicked
                  ? const Color(0xFFFFFFFF)
                  : tokenColor(tokens.panelFg, scheme),
            ),
          ),
        ),
      ),
    ),
  );
}

/// One place's cells, side by side, each as its column states it.
final class _WaypointCells extends StatelessWidget {
  const _WaypointCells({
    required this.row,
    required this.series,
    required this.columns,
    required this.units,
    required this.scope,
    required this.word,
    required this.formatCutoffAt,
    required this.foreground,
  });

  final ItineraryWaypointRow row;
  final ElevationSeries series;
  final List<WaypointTableColumn> columns;
  final UnitPreferences units;
  final ElementsScope scope;
  final String Function(String path) word;
  final String Function(DateTime cutoffAt)? formatCutoffAt;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final column in columns)
        Expanded(
          child: _WaypointCell(
            cell: waypointRowCell(
              row,
              column,
              scope.markerGlyphs,
              units,
              formatCutoffAt: formatCutoffAt,
            ),
            series: series,
            units: units,
            scope: scope,
            word: word,
            foreground: foreground,
          ),
        ),
    ],
  );
}

/// One cell of a waypoint table's row, as its column states it.
final class _WaypointCell extends StatelessWidget {
  const _WaypointCell({
    required this.cell,
    required this.series,
    required this.units,
    required this.scope,
    required this.word,
    required this.foreground,
  });

  /// What the cell states.
  final WaypointRowCell cell;

  /// The series a sparkline is drawn from.
  final ElevationSeries series;

  /// The units the figures are written in.
  final UnitPreferences units;

  /// The scope whose marker set draws the glyphs.
  final ElementsScope scope;

  /// The word at a path of the scope's words or the app's.
  final String Function(String path) word;

  /// The colour the glyphs are drawn in.
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final figures = style.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return switch (cell) {
      WaypointRowCellWaypoint(:final glyph, :final name) => Row(
        children: [
          Glyph(
            name: glyph,
            set: scope.markerGlyphs,
            size: 16,
            color: foreground,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name ?? word('profile.unlabelledWaypoint'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      WaypointRowCellProfile(:final lit) => SizedBox(
        height: 24,
        child: ItinerarySparkline(series: series, lit: lit),
      ),
      WaypointRowCellDistance(:final total) => Text(
        formatDistance(total, units),
        style: figures,
      ),
      WaypointRowCellElevation(:final ascent, :final descent) => Text(
        [
          if (ascent != null) '+${formatElevation(ascent, units)}',
          if (descent != null) '-${formatElevation(descent, units)}',
        ].join(' '),
        style: figures,
      ),
      WaypointRowCellAltitude(:final altitude) => Text(
        formatElevation(altitude, units),
        style: figures,
      ),
      WaypointRowCellAmenities(:final amenities) => Wrap(
        spacing: 4,
        runSpacing: 2,
        children: [
          for (final amenity in amenities)
            _AmenityMark(
              amenity: amenity,
              scope: scope,
              foreground: foreground,
              style: style.copyWith(fontSize: 10),
            ),
        ],
      ),
      WaypointRowCellCutoff(:final moment) => Text(
        moment ?? '',
        maxLines: 3,
        style: style.copyWith(fontSize: 12),
      ),
      WaypointRowCellProperties(:final fields) => Text(
        [
          for (final field in fields) '${field.label}: ${field.value}',
        ].join('\n'),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: style.copyWith(fontSize: 12),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

/// An amenity a waypoint offers, drawn by its glyph where the scope's marker set holds one and
/// written as its badge's fallback where it does not.
final class _AmenityMark extends StatelessWidget {
  const _AmenityMark({
    required this.amenity,
    required this.scope,
    required this.foreground,
    required this.style,
  });

  /// The amenity marked.
  final rest_schema.WaypointAmenity amenity;

  /// The scope whose marker set draws the glyph and whose words name the amenity.
  final ElementsScope scope;

  /// The colour the glyph is drawn in.
  final Color foreground;

  /// The style a fallback is written in.
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final glyph = amenityGlyph(amenity);
    final name = amenityName(amenity, scope);
    if (scope.markerGlyphs.markup.containsKey(glyph)) {
      return Glyph(
        name: glyph,
        set: scope.markerGlyphs,
        size: 14,
        color: foreground,
        label: name,
      );
    }
    return Text(badgeFallback(name, BadgeSurface.cell) ?? '', style: style);
  }
}
