import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/contracts/cursor_marker_point.dart';
import '../../map/engines/map_engine.dart';
import '../contracts/itinerary_drawing.dart';
import '../contracts/map_target.dart';
import '../contracts/profile_coloring.dart';
import '../contracts/profile_part.dart';
import '../engines/itinerary_reading.dart';
import '../engines/map_link.dart';
import '../engines/prepare_format_date_time_once.dart';
import '../rules/data_color.dart';
import '../rules/token_color.dart';
import 'mountaya_scope.dart';
import 'profile_chart.dart';
import 'profile_distance_axis.dart';
import 'profile_navigator.dart';
import 'tap_target.dart';

/// The chart's height where the profile is given no height of its own, in logical pixels, as
/// both native SDKs draw it.
const double _chartHeight = 100;

/// The narrowest a chart is drawn, in logical pixels, where the profile is given a height.
const double _chartMinHeight = 100;

/// The least height of the strip of section chips, in logical pixels.
const double _chipsHeight = 36;

/// The room above and below a section chip's two lines, in logical pixels.
const double _chipInset = 4;

/// An itinerary's elevation profile: the stat strip over it, the curve and what stands on it,
/// and, as the app asks, the elevation scale, the distance scale with the places' names, a band
/// strip, a chip per leg and a navigator over the window drawn.
///
/// ```dart
/// SizedBox(
///   height: 200,
///   child: ItineraryProfile(cache: itineraries, itineraryId: 'itin_abc', map: map),
/// )
/// ```
///
/// It reads its itinerary through [engine], the app's, or through an engine of its own over
/// [cache] for [itineraryId] on [surface], which it builds, asks again as the question changes and
/// closes as it goes; [cache] is the app's `ItineraryResourceCache`, so every element over one
/// itinerary makes one read between them. A chain the app states, [legs], is also the curve. An
/// itinerary with no altitude draws no plot and states its empty line, its strip still stating its
/// length. Each failure to read is handed to [onError] once.
///
/// Every figure is Geo's profile rules', drawn in a 100-unit square stretched over the chart: the
/// scale anchored on [anchor], the curve painted as [coloring] asks, the places pinned on the curve
/// with their services above them and their names under the axis, and the cut-offs marked where
/// [formatCutoffAt] writes them. The chart is painted in layers: the curve is kept for its series
/// and repainted only as it changes, and the cursor repaints over it on the scrub alone.
///
/// A scrub reads the window through 240 columns, the cursor standing on a sample: the strip then
/// states the cursor's distance, altitude and grade, unless the card at the cursor,
/// [ProfilePart.tooltip], states them. While a scrub stands over a profile with a [map], a marker
/// stands on the map at the sample, under [markerId] in [markerColor], moved at most once a frame
/// by its position alone, and the leg under the cursor is lit on the map's emphasis slot in
/// [emphasisColor], sent once per leg; both are taken down as the scrub ends or the profile goes.
/// The itinerary's geometry is never sent again. [onHover] takes the map over, as in both native
/// SDKs: it is handed the sample the cursor stands on, or `null` as the scrub ends, and the profile
/// writes nothing to the map. A cursor resting on a sample tells nothing again.
///
/// The window is the app's where it hands [window], held to the itinerary and to the narrowest
/// window, and the profile's own otherwise, which the navigator moves and a new itinerary resets;
/// either way [onWindowChanged] is handed each move. [highlighted] lights the leg a segment id
/// names, its own or a member's, tinted under the curve; a tap on a leg's chip hands its id to
/// [onSegmentTap], and a tap on a pin hands its place's id to [onWaypointTap]. A profile not
/// [enabled] draws everything and lets go of its cursor, and nothing in it is scrubbed, moved or
/// pressed.
///
/// Its words are the scope's `profile` and `amenities` sections, each replaced by [strings] where
/// it names the word's path, its figures written in [units], the scope's locale in metric unless
/// the app hands others, and its colours the scope's tokens. It fills the height it is given, its
/// chart taking what the parts leave, and draws its chart 100 logical pixels high where its height
/// is unbounded. The distance scale and the chips grow with the reader's text scale.
final class ItineraryProfile extends StatefulWidget {
  /// The profile of [itineraryId] read through [cache] on [surface], with an engine of the
  /// profile's own that it builds, asks again as the question changes and closes as it goes.
  ///
  /// [ItineraryProfile.engine] renders the app's engine instead.
  const ItineraryProfile({
    super.key,
    required ItineraryResourceCache this.cache,
    this.itineraryId,
    this.surface,
    this.legs,
    this.map,
    this.units,
    this.stats = defaultStatStripStats,
    this.coloring = const ProfileColoring.plain(),
    this.bands = const [],
    this.parts = ProfilePart.standard,
    this.anchor = ProfileAnchor.route,
    this.window,
    this.highlighted,
    this.emphasisColor,
    this.markerId = profileCursorMarkerId,
    this.markerColor,
    this.formatCutoffAt,
    this.enabled = true,
    this.onHover,
    this.onWindowChanged,
    this.onSegmentTap,
    this.onWaypointTap,
    this.onError,
    this.strings,
  }) : engine = null;

  /// The profile of the itinerary the app's [engine] reads, which the profile never closes.
  ///
  /// Where Swift and Kotlin overload one initializer on the engine and on the cache, Dart has two
  /// constructors, so a profile handed neither or both does not compile.
  const ItineraryProfile.engine({
    super.key,
    required ItineraryResourceEngine this.engine,
    this.legs,
    this.map,
    this.units,
    this.stats = defaultStatStripStats,
    this.coloring = const ProfileColoring.plain(),
    this.bands = const [],
    this.parts = ProfilePart.standard,
    this.anchor = ProfileAnchor.route,
    this.window,
    this.highlighted,
    this.emphasisColor,
    this.markerId = profileCursorMarkerId,
    this.markerColor,
    this.formatCutoffAt,
    this.enabled = true,
    this.onHover,
    this.onWindowChanged,
    this.onSegmentTap,
    this.onWaypointTap,
    this.onError,
    this.strings,
  }) : cache = null,
       itineraryId = null,
       surface = null;

  /// The app's engine reading the itinerary, which the profile never closes, as
  /// [ItineraryProfile.engine] takes it; `null` where the profile reads through [cache].
  final ItineraryResourceEngine? engine;

  /// The answers the elements reading through one client share, which the profile reads
  /// [itineraryId] through with an engine of its own; `null` where it renders the app's [engine].
  final ItineraryResourceCache? cache;

  /// The itinerary read through [cache], `null` or empty for none.
  final String? itineraryId;

  /// The surface the itinerary is read on through [cache], the published one where `null`.
  final rest_schema.ReadSurface? surface;

  /// A chain of legs the app states, standing in for the itinerary's own and being its curve.
  final List<ItineraryLeg>? legs;

  /// The map a scrub pins its marker on and lights its leg on, or `null` for none.
  final MapEngine? map;

  /// The units every figure is written in, the scope's locale in metric where `null`.
  final UnitPreferences? units;

  /// The figures the strip over the chart states, in order; none draws no strip.
  final List<StatStripStat> stats;

  /// How the curve and the area under it are painted.
  final ProfileColoring coloring;

  /// Coloured stretches drawn as a strip under the chart, none where empty.
  final List<ProfileClass> bands;

  /// The parts drawn beside the curve.
  final Set<ProfilePart> parts;

  /// What the elevation scale is anchored on.
  final ProfileAnchor anchor;

  /// The stretch drawn, the whole itinerary where `null`, held by the app where it hands one.
  final ProfileRange? window;

  /// A segment id whose leg is tinted under the curve, `null` for none.
  final String? highlighted;

  /// The colour the map's emphasis slot lights a leg in, `#rrggbb`, the slot's own where `null`.
  final String? emphasisColor;

  /// The id the cursor's marker is pinned under on [map].
  final String markerId;

  /// The colour of the cursor's marker, `#rrggbb`, the map's accent where `null`.
  final String? markerColor;

  /// Writes a cut-off's moment, the app's time zone being its own; no cut-off is written without
  /// one.
  final String Function(DateTime cutoffAt)? formatCutoffAt;

  /// Whether the chart may be scrubbed, its window moved and its chips and pins pressed.
  final bool enabled;

  /// Called with the sample the cursor stands on, `null` as the scrub ends, in place of the
  /// map's writes.
  final ValueChanged<ElevationPoint?>? onHover;

  /// Called with each window the navigator leaves.
  final ValueChanged<ProfileRange>? onWindowChanged;

  /// Called with the id of the leg whose chip is tapped.
  final ValueChanged<String>? onSegmentTap;

  /// Called with the id of the place whose pin is tapped.
  final ValueChanged<String>? onWaypointTap;

  /// Called with each failure to read the itinerary, once.
  final ValueChanged<Object>? onError;

  /// Words replacing the scope's, keyed by their path, `profile.empty`.
  final Map<String, String>? strings;

  @override
  State<ItineraryProfile> createState() => _ItineraryProfileState();
}

final class _ItineraryProfileState extends State<ItineraryProfile> {
  final ValueNotifier<int?> _cursor = ValueNotifier(null);
  ItineraryReading? _reading;
  MapLink? _link;
  ProfileRange? _ownWindow;

  @override
  void initState() {
    super.initState();
    // The cut-offs are written by the app, through Geo's `formatDateTime` as often as not: its
    // zones are decoded once the first frame is drawn, off the UI isolate.
    prepareFormatDateTimeOnce();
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
  void didUpdateWidget(ItineraryProfile oldWidget) {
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
    if (!identical(oldWidget.map, widget.map) ||
        oldWidget.markerId != widget.markerId) {
      if (oldWidget.map case final map?) _link?.release(map, map);
      _link = MapLink(widget.markerId);
    }
    if (asked || (oldWidget.enabled && !widget.enabled)) {
      // A new itinerary starts over, its window and its cursor, and a profile turned off lets go of
      // its cursor.
      if (asked) _ownWindow = null;
      _leave();
    }
  }

  @override
  void dispose() {
    if (widget.map case final map?) _link?.release(map, map);
    _reading?.close();
    _cursor.dispose();
    super.dispose();
  }

  /// Takes the cursor away without telling [ItineraryProfile.onHover] during a build, and tells
  /// it once the frame is drawn.
  void _leave() {
    final link = _link;
    final hadCursor = _cursor.value != null || link?.pointed != null;
    link?.point(null);
    if (widget.map case final map?) link?.release(map, map);
    if (!hadCursor) return;
    _cursor.value = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onHover?.call(null);
    });
  }

  /// Moves the cursor to the sample at [index], or takes it away, and tells it:
  /// [ItineraryProfile.onHover] where the app hands it, and otherwise the map, written at the
  /// start of the next frame.
  void _scrub(int? index) {
    final link = _link;
    if (link == null || !link.point(index, isEnabled: widget.enabled)) return;
    _cursor.value = index;
    final drawing = _reading?.drawing;
    final points = drawing?.series.points ?? const <ElevationPoint>[];
    final point = index != null && index >= 0 && index < points.length
        ? points[index]
        : null;
    if (widget.onHover case final onHover?) {
      onHover(point);
      return;
    }
    if (widget.map case final map?) {
      link.schedule(
        drawing?.cursorTarget(point?.index) ?? const MapTarget(),
        map,
        map,
        markerColor: widget.markerColor,
        emphasisColor: widget.emphasisColor,
      );
    }
  }

  void _windowMoved(ProfileRange moved) {
    if (widget.window == null) setState(() => _ownWindow = moved);
    widget.onWindowChanged?.call(moved);
  }

  @override
  Widget build(BuildContext context) {
    final reading = _reading;
    if (reading == null) return const SizedBox.shrink();
    final scope = MountayaScope.of(context);
    String word(String path) => widget.strings?[path] ?? scope.word(path);
    final units = widget.units ?? UnitPreferences(language: scope.locale);
    return Semantics(
      label: word('profile.title'),
      container: true,
      child: ValueListenableBuilder<ItineraryResource>(
        valueListenable: reading.resources,
        builder: (context, resource, _) => LayoutBuilder(
          builder: (context, constraints) => _ProfileBody(
            profile: widget,
            drawing: reading.drawingOf(resource, widget.legs),
            units: units,
            word: word,
            bounded: constraints.hasBoundedHeight,
            cursor: _cursor,
            ownWindow: _ownWindow,
            onScrub: _scrub,
            onWindowMoved: _windowMoved,
          ),
        ),
      ),
    );
  }
}

/// Everything a profile draws below its reading of the itinerary: the strip of its figures, the
/// chart, and the parts under it the app asks for.
final class _ProfileBody extends StatelessWidget {
  const _ProfileBody({
    required this.profile,
    required this.drawing,
    required this.units,
    required this.word,
    required this.bounded,
    required this.cursor,
    required this.ownWindow,
    required this.onScrub,
    required this.onWindowMoved,
  });

  /// The profile as the app configured it.
  final ItineraryProfile profile;

  /// The drawing of the itinerary shown.
  final ItineraryDrawing drawing;

  /// The reader's units.
  final UnitPreferences units;

  /// The word at a path of the scope's words or the app's.
  final String Function(String path) word;

  /// Whether the profile is laid out within a bounded height, which its chart then fills.
  final bool bounded;

  /// The sample the cursor stands on, which a scrub moves.
  final ValueNotifier<int?> cursor;

  /// The window the profile holds where the app holds none.
  final ProfileRange? ownWindow;

  /// Called with the sample a scrub stands on, `null` as it ends.
  final ValueChanged<int?> onScrub;

  /// Called with each window the navigator leaves.
  final ValueChanged<ProfileRange> onWindowMoved;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final series = drawing.series;
    final parts = profile.parts;
    // Where the card at the cursor states what it stands on, the strip states the itinerary's own
    // figures, which no scrub moves, so it reads no cursor and stands in a layer of its own.
    final strip = profile.stats.isEmpty
        ? null
        : parts.contains(ProfilePart.tooltip)
        ? RepaintBoundary(
            child: _StatStrip(
              cells: statStripCells(
                drawing.characteristics,
                null,
                stats: profile.stats,
              ),
              units: units,
              word: word,
            ),
          )
        : ValueListenableBuilder<int?>(
            valueListenable: cursor,
            builder: (context, index, _) => _StatStrip(
              cells: statStripCells(
                drawing.characteristics,
                _stripCursor(series, index),
                stats: profile.stats,
              ),
              units: units,
              word: word,
            ),
          );
    if (!series.hasElevation) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ?strip,
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              word('profile.empty'),
              style: DefaultTextStyle.of(context).style.copyWith(
                fontSize: 13,
                color: tokenColor(tokens.dimmed, scheme),
              ),
            ),
          ),
        ],
      );
    }
    final total = series.totalDistance;
    final window = clampRange(
      profile.window ?? ownWindow ?? drawing.whole,
      total,
    );
    final domain =
        profile.anchor == ProfileAnchor.route ||
            (profile.anchor == ProfileAnchor.window && window == drawing.whole)
        ? profileDomain(series)
        : anchoredDomain(series, profile.anchor, window);
    final placement = placeOnCurve(
      series,
      drawing.geometry,
      domain,
      window,
      drawing.places,
    );
    final classes = profile.coloring.classify(series, word);
    final highlighted = profile.highlighted;
    final litRow = highlighted == null
        ? null
        : drawing.rows
              .where((row) => rowStandsFor(row, highlighted))
              .firstOrNull;
    // Each part a scrub does not move is a layer of its own, so the strip relaying out under a
    // moving cursor repaints none of them (`profile-cursor`): the chart's cursor and its card
    // are layers of their own within it.
    final chart = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _chartMinHeight),
      child: RepaintBoundary(
        child: ProfileChart(
          series: series,
          domain: domain,
          window: window,
          painted: profile.coloring.painted(classes),
          placement: placement,
          stacks: parts.contains(ProfilePart.amenities)
              ? amenityStacks(placement.pins)
              : const [],
          classes: classes,
          cursor: cursor,
          units: units,
          words: word,
          onHover: onScrub,
          lit: switch (litRow) {
            final row? => ProfileRange(from: row.from, to: row.to),
            null => null,
          },
          showsReadout: parts.contains(ProfilePart.tooltip),
          showsElevationAxis: parts.contains(ProfilePart.elevationAxis),
          formatCutoffAt: profile.formatCutoffAt,
          enabled: profile.enabled,
          onWaypointTap: profile.onWaypointTap,
        ),
      ),
    );
    return Column(
      mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (strip != null)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: strip),
        if (bounded)
          Expanded(child: chart)
        else
          SizedBox(height: _chartHeight, child: chart),
        if (parts.contains(ProfilePart.distanceAxis))
          RepaintBoundary(
            child: ProfileDistanceAxis(
              totalDistance: total,
              window: window,
              dividers: placement.dividers,
              units: units,
            ),
          ),
        if (profile.bands.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: RepaintBoundary(
              child: _StretchStrip(
                spans: placeSpans(profile.bands, total, window),
                label: word('profile.bands'),
                unlabelled: word('profile.unlabelledBand'),
              ),
            ),
          ),
        if (parts.contains(ProfilePart.sections))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: RepaintBoundary(
              child: _SectionChips(
                rows: placeSpans(drawing.rows, total, window),
                units: units,
                label: word('profile.sections'),
                accent: tokenColor(tokens.accent, scheme),
                enabled: profile.enabled,
                onSegmentTap: profile.onSegmentTap,
              ),
            ),
          ),
        if (parts.contains(ProfilePart.navigator))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: RepaintBoundary(
              child: ProfileNavigator(
                series: series,
                domain: profileDomain(series),
                window: window,
                words: word,
                enabled: profile.enabled,
                onWindowChanged: onWindowMoved,
              ),
            ),
          ),
      ],
    );
  }

  /// What the strip states of the cursor standing on the sample at [index], or `null` for none.
  static StatStripCursor? _stripCursor(ElevationSeries series, int? index) {
    final points = series.points;
    if (index == null || index < 0 || index >= points.length) return null;
    final point = points[index];
    return StatStripCursor(
      distance: point.distance,
      elevation: point.elevation,
      grade: gradeAt(points, point.distance),
    );
  }
}

/// The row of figures over a profile: each its word over its value, written in the reader's
/// units, a difficulty as the itinerary writes it.
final class _StatStrip extends StatelessWidget {
  const _StatStrip({
    required this.cells,
    required this.units,
    required this.word,
  });

  final List<StatStripCell> cells;
  final UnitPreferences units;
  final String Function(String path) word;

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final base = DefaultTextStyle.of(context).style;
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final cell in cells)
          MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  word('profile.${cell.stat.id}'),
                  style: base.copyWith(
                    fontSize: 10,
                    color: tokenColor(tokens.dimmed, scheme),
                  ),
                ),
                Text(
                  _value(cell),
                  style: base.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: tokenColor(tokens.panelFg, scheme),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// A cell's figure as the reader's units write it.
  String _value(StatStripCell cell) => switch (cell.stat) {
    StatStripStat.distance => formatDistance(cell.number, units),
    StatStripStat.duration => formatDuration(cell.number, units),
    StatStripStat.ascent ||
    StatStripStat.descent ||
    StatStripStat.elevation => formatElevation(cell.number, units),
    StatStripStat.grade => formatSlope(cell.number, units),
    StatStripStat.difficulty => cell.difficulty?.value ?? '',
  };
}

/// The strip of coloured stretches under a profile's chart, each placed where it overlaps the
/// window, painted in its colour and read by its word.
final class _StretchStrip extends StatelessWidget {
  const _StretchStrip({
    required this.spans,
    required this.label,
    required this.unlabelled,
  });

  final List<PlacedSpan<ProfileClass>> spans;
  final String label;
  final String unlabelled;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    container: true,
    child: SizedBox(
      height: 8,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Stack(
            children: [
              for (final placed in spans)
                Positioned(
                  key: ValueKey(placed.index),
                  left: placed.start / profileViewBox * width,
                  width: math.max(
                    0,
                    (placed.end - placed.start) / profileViewBox * width,
                  ),
                  top: 0,
                  bottom: 0,
                  child: Semantics(
                    label: placed.span.label.isEmpty
                        ? unlabelled
                        : placed.span.label,
                    child: ColoredBox(
                      color:
                          dataColor(placed.span.color) ??
                          const Color(0x00000000),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

/// A chip per leg under a profile's chart, each as wide as its leg's stretch of the window and
/// stating its length and climb, tapped to hand its id on.
///
/// The strip is 36 logical pixels high, taller where the reader's text scale lays its two lines out
/// taller, so a chip never clips its words, and a hardware keyboard presses a chip as a tap does.
final class _SectionChips extends StatelessWidget {
  const _SectionChips({
    required this.rows,
    required this.units,
    required this.label,
    required this.accent,
    required this.enabled,
    required this.onSegmentTap,
  });

  final List<PlacedSpan<ItinerarySegmentRow>> rows;
  final UnitPreferences units;
  final String label;
  final Color accent;
  final bool enabled;
  final ValueChanged<String>? onSegmentTap;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.copyWith(fontSize: 10);
    final scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final line = style.copyWith(fontWeight: FontWeight.w600);
    final height = math.max(
      _chipsHeight,
      _lineHeight(line, scaler) + _lineHeight(style, scaler) + 2 * _chipInset,
    );
    return Semantics(
      label: label,
      container: true,
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Stack(
              children: [
                for (final placed in rows)
                  Positioned(
                    key: ValueKey(placed.span.key),
                    left: placed.start / profileViewBox * width + 1,
                    width: math.max(
                      0,
                      (placed.end - placed.start) / profileViewBox * width - 2,
                    ),
                    top: 0,
                    bottom: 0,
                    child: _SectionChip(
                      row: placed.span,
                      style: style,
                      units: units,
                      accent: accent,
                      enabled: enabled,
                      onSegmentTap: onSegmentTap,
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

/// One leg's chip under a profile: its name over its figures, on its colour, tapped where the app
/// hands [onSegmentTap].
final class _SectionChip extends StatelessWidget {
  const _SectionChip({
    required this.row,
    required this.style,
    required this.units,
    required this.accent,
    required this.enabled,
    required this.onSegmentTap,
  });

  /// The leg the chip stands for.
  final ItinerarySegmentRow row;

  /// The style the chip's figures are written in.
  final TextStyle style;

  /// The reader's units.
  final UnitPreferences units;

  /// The colour a leg of no colour of its own is drawn in.
  final Color accent;

  /// Whether a tap is answered.
  final bool enabled;

  /// Called with the id of the leg whose chip is tapped, or `null` where nothing answers one.
  final ValueChanged<String>? onSegmentTap;

  @override
  Widget build(BuildContext context) {
    final figures = [
      for (final cell in sectionChipCells(row.metrics))
        switch (cell.stat) {
          SectionChipStat.distance => formatDistance(cell.value, units),
          SectionChipStat.ascent => '+${formatElevation(cell.value, units)}',
          SectionChipStat.descent => '-${formatElevation(cell.value, units)}',
          SectionChipStat.grade => formatSlope(cell.value, units),
        },
    ];
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: (dataColor(row.color) ?? accent).withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            row.name,
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: style.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            figures.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: style,
          ),
        ],
      ),
    );
    final onTap = onSegmentTap;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        enabled: onTap == null ? null : enabled,
        child: onTap == null
            ? chip
            : TapTarget(
                onTap: () => onTap(row.id),
                enabled: enabled,
                borderRadius: BorderRadius.circular(4),
                child: chip,
              ),
      ),
    );
  }
}

/// How high one line of [style] is laid out under [scaler], in logical pixels.
double _lineHeight(TextStyle style, TextScaler scaler) {
  final painter = TextPainter(
    text: TextSpan(text: 'Hg', style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}
