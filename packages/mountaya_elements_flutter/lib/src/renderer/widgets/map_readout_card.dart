import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/contracts/map_readout.dart';
import '../rules/token_color.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// How long a copy's button says the coordinates were copied.
const Duration _copiedFor = Duration(seconds: 1);

/// The side of a slope's colour mark, in logical pixels.
const double _swatch = 10;

/// The readout a right-click or a long press opened on a map, its rows laid out
/// by Geo's `readoutRows` from what [readout] holds of the point: the point of
/// interest, the classic overlay's band beside the moment the map shows, the
/// terrain, the coordinates with a copy action beneath them, a note to zoom in
/// and the zone, its level written in its level's colour, each written in the
/// scope's words and the reader's [units], and a moment by
/// the locale services as a medium date with a short time in [timeZone], the
/// device's own, which the view reads, never one an app hands. A row whose
/// moment cannot be written, before the device's zone is known, where the
/// device names none, or where the tz database holds no zone of that name, is
/// left out: the band's line of its moment, the moment's own row with the room
/// before it, and a zone's window, whole, where a bound it states cannot be
/// written. No moment is written in another zone, as ISO 8601 writes it, or
/// as an empty word.
///
/// The band is the one read as the readout opened; the moment is read as the
/// card is drawn, Geo's `overlayInstant` of the map's pin [instant] on the
/// clock's reading, so a pin moved while the readout stands moves the moment
/// live and leaves the band as it was read, as `sdk-swift`'s and
/// `sdk-kotlin`'s cards draw it.
///
/// It is `ElementLayout.readoutWidth` wide and holds no place link, no waypoint
/// action and no street-level view.
final class MapReadoutCard extends StatefulWidget {
  /// The card of [readout], written in [units] and [timeZone].
  const MapReadoutCard({
    super.key,
    required this.readout,
    required this.instant,
    required this.timeZone,
    required this.units,
  });

  /// The readout open.
  final MapReadout readout;

  /// The instant the map's time-aware overlays are drawn for,
  /// `MapState.instant`, or `null` where none is pinned.
  final DateTime? instant;

  /// The device's time zone, its IANA name, which every moment is written
  /// in, or `null` before it is known and where the device names none, where
  /// the card writes no moment.
  final String? timeZone;

  /// The reader's units.
  final UnitPreferences units;

  @override
  State<MapReadoutCard> createState() => _MapReadoutCardState();
}

final class _MapReadoutCardState extends State<MapReadoutCard>
    with SingleTickerProviderStateMixin {
  bool _isCopied = false;

  /// The span the copy's button says the coordinates were copied for, run again on each copy.
  late final AnimationController _copied =
      AnimationController(vsync: this, duration: _copiedFor)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            setState(() => _isCopied = false);
          }
        });

  @override
  void dispose() {
    _copied.dispose();
    super.dispose();
  }

  /// Writes [pair] to the clipboard and ticks the button, catching its own
  /// failure since nobody awaits it: a copy the platform refuses, or one no
  /// platform answers, leaves the button unticked.
  Future<void> _copy(String pair) async {
    try {
      await Clipboard.setData(ClipboardData(text: pair));
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
    if (!mounted) return;
    setState(() => _isCopied = true);
    unawaited(_copied.forward(from: 0));
  }

  @override
  Widget build(BuildContext context) {
    final scope = MountayaScope.of(context);
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final readout = widget.readout;
    final overlay = _overlay(readout, scope.language);
    final rows = [
      for (final row in readoutRows(
        position: readout.position,
        zoom: readout.zoom,
        terrain: readout.terrain,
        poi: readout.poi,
        zone: readout.zone,
        overlay: overlay,
        bandMin: readout.bandMin,
        bandMax: readout.bandMax,
        instant: overlay == null
            ? null
            : overlayInstant(widget.instant, clock.now()),
      ))
        // A moment's own row whose moment cannot be written is left out with
        // the room laid before it, never drawn empty.
        if (row is! ReadoutInstantRow ||
            _momentOf(row.moment, scope.locale, widget.timeZone) != null)
          row,
    ];
    final dimmed = tokenColor(tokens.dimmed, scheme);
    return SizedBox(
      width: ElementLayout.readoutWidth,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokenColor(tokens.panelBg, scheme),
          border: Border.all(color: tokenColor(tokens.panelBorder, scheme)),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: DefaultTextStyle(
          style: TextStyle(
            color: tokenColor(tokens.panelFg, scheme),
            fontSize: 13,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < rows.length; index += 1) ...[
                  if (index > 0) const SizedBox(height: 8),
                  _ReadoutRowView(
                    row: rows[index],
                    scope: scope,
                    units: widget.units,
                    timeZone: widget.timeZone,
                    isCopied: _isCopied,
                    onCopy: (pair) => unawaited(_copy(pair)),
                    accent: tokenColor(tokens.accent, scheme),
                    dimmed: dimmed,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The classic overlay [readout] was read under, its name in [language], Geo's
  /// `readoutOverlayOf`, or `null`.
  ReadoutOverlay? _overlay(MapReadout readout, String language) {
    final slug = readout.overlay;
    final catalogue = readout.layersManifest;
    if (slug == null || catalogue == null) return null;
    return readoutOverlayOf(catalogue, slug, language);
  }
}

/// [instant] as a medium date with a short time in [locale] and [timeZone], the device's, or
/// `null` where it cannot be written: while [timeZone] is `null`, and where the tz database holds
/// no zone of that name.
String? _momentOf(DateTime instant, String locale, String? timeZone) =>
    timeZone == null
    ? null
    : formatDateTime(
        instant,
        locale,
        timeZone,
        dateLength: DateLength.medium,
        timeLength: TimeLength.short,
      );

/// One row of a map's readout, as Geo's `readoutRows` lays it out: written in the scope's words
/// and the reader's [units], and a moment as a medium date with a short time in [timeZone], each
/// line that carries a moment left out where the moment cannot be written.
final class _ReadoutRowView extends StatelessWidget {
  const _ReadoutRowView({
    required this.row,
    required this.scope,
    required this.units,
    required this.timeZone,
    required this.isCopied,
    required this.onCopy,
    required this.accent,
    required this.dimmed,
  });

  /// The row drawn.
  final ReadoutRow row;

  /// The scope whose words and locale the row is written in.
  final ElementsScope scope;

  /// The reader's units.
  final UnitPreferences units;

  /// The device's time zone, which every moment is written in, or `null`
  /// before it is known and where the device names none.
  final String? timeZone;

  /// Whether the copy's button says the coordinates were just copied.
  final bool isCopied;

  /// Called with the pair of coordinates the copy's button copies.
  final ValueChanged<String> onCopy;

  /// The colour the copy's button is written in.
  final Color accent;

  /// The colour a caption is written in.
  final Color dimmed;

  /// The moment [instant] in the scope's locale and the device's time zone,
  /// or `null` where it cannot be written (`_momentOf`).
  String? _moment(DateTime instant) =>
      _momentOf(instant, scope.locale, timeZone);

  /// The words of [window], or `null` where a bound it states cannot be
  /// written, so the window is left out whole rather than written with a
  /// bound missing.
  String? _window(ReadoutWindow window) {
    final bounds = <String, String>{};
    for (final (name, bound) in [
      ('start', window.start),
      ('end', window.end),
    ]) {
      if (bound == null) continue;
      final written = _moment(bound);
      if (written == null) return null;
      bounds[name] = written;
    }
    return filledTextByName(scope.word(window.word), bounds);
  }

  String _value(ReadoutBandRow row, double value) {
    final units = row.pace == null
        ? this.units
        : this.units.copyWith(pace: row.pace);
    return switch (row.measure) {
      ReadoutMeasure.temperature => formatTemperature(value, units),
      ReadoutMeasure.humidity => formatHumidity(value, units),
      ReadoutMeasure.snowfall => formatSnowfall(value, units),
      ReadoutMeasure.distance => formatDistance(value, units),
      ReadoutMeasure.speed => formatSpeed(value, units),
    };
  }

  @override
  Widget build(BuildContext context) {
    final row = this.row;
    _Caption caption(String text) => _Caption(text: text, color: dimmed);
    switch (row) {
      case ReadoutPoiRow(:final name, :final label):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (name != null)
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
            caption(label),
          ],
        );
      case ReadoutBandRow():
        final values = row.values;
        final written = row.word == null
            ? _value(row, values.first)
            : filledTextByName(scope.word('readout.overlayRange'), {
                'min': _value(row, values.first),
                'max': _value(row, values.last),
              });
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            caption(row.overlay),
            Text(written),
            if (row.time case final time?)
              if (_moment(time.moment) case final moment?)
                caption(
                  filledTextByName(scope.word(time.word), {'moment': moment}),
                ),
          ],
        );
      case ReadoutTerrainRow(:final readings):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final reading in readings)
              Row(
                children: [
                  Expanded(child: caption(scope.word(reading.word))),
                  if (reading.color case final color?) ...[
                    _Swatch(color: color),
                    const SizedBox(width: 6),
                  ],
                  Text(switch (reading.kind) {
                    ReadoutReadingKind.altitude => formatElevation(
                      reading.value,
                      units,
                    ),
                    ReadoutReadingKind.slope => formatSlope(
                      reading.value,
                      units,
                    ),
                    // The aspect is a bearing, written in whole degrees
                    // whatever slope unit the reader picked, beside its
                    // direction's word, as `sdk-kotlin` writes it.
                    ReadoutReadingKind.aspect => [
                      formatSlope(
                        reading.value,
                        UnitPreferences(language: units.language),
                      ),
                      if (reading.cardinalWord case final word?)
                        scope.word(word),
                    ].where((part) => part.isNotEmpty).join(' · '),
                  }),
                ],
              ),
          ],
        );
      case ReadoutInstantRow(:final moment, :final word):
        final written = _moment(moment);
        if (written == null) return const SizedBox.shrink();
        return caption(filledTextByName(scope.word(word), {'moment': written}));
      case ReadoutCoordinatesRow(:final text, :final copy, :final word):
        // The copy action stands beneath the coordinates, as `sdk-swift`'s
        // and `sdk-kotlin`'s cards draw it.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            caption(scope.word(word)),
            Text(text),
            TapTarget(
              onTap: () => onCopy(copy),
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              child: Text(
                scope.word(
                  isCopied ? 'readout.copied' : 'readout.copyCoordinates',
                ),
                style: TextStyle(color: accent, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      case ReadoutZoomInRow(:final word):
        return caption(scope.word(word));
      case ReadoutZoneRow():
        final window = row.window;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            caption(scope.word(row.word)),
            if (row.name case final name?)
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (row.description case final description?) Text(description),
            // The level's word alone, written in its level's colour, as the
            // contract says and `sdk-swift` and `sdk-kotlin` write it.
            Text(
              row.levelWord == null
                  ? row.level
                  : scope.word('${row.levelWord}'),
              style: TextStyle(color: hexColor(HexColor(hex: row.color))),
            ),
            if (window != null)
              if (_window(window) case final written?) caption(written),
          ],
        );
    }
  }
}

/// A readout row's caption, [text] in the [color] a caption is written in.
final class _Caption extends StatelessWidget {
  const _Caption({required this.text, required this.color});

  /// The caption's text.
  final String text;

  /// The colour the caption is written in.
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(color: color, fontSize: 12));
}

/// A slope's colour mark, a disc of [color], a hex colour.
final class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  /// The disc's colour, `#rrggbb`.
  final String color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _swatch,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: hexColor(HexColor(hex: color)),
        shape: BoxShape.circle,
      ),
    ),
  );
}
