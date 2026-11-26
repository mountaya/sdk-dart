import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
// ignore: implementation_imports
import 'package:mountaya_geo/src/format/rules/locale_date_text.dart'
    show localeMomentText;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../engines/engine_listenable.dart';
import '../engines/panel_row_cache.dart';
import '../rules/scope_word.dart';
import '../rules/token_color.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';
import 'panel_card.dart';
import 'panel_card_grid.dart';
import 'panel_frame.dart';
import 'panel_heading.dart';
import 'panel_segments.dart';
import 'panel_surface.dart';
import 'panel_switch_row.dart';
import 'time_slider.dart';

/// The room between two cards of a grid, in logical pixels.
const double _cardGap = 8;

/// The side of the lock a held time section's heading wears, in logical
/// pixels.
const double _lockSize = 14;

/// A map's layers picker, Geo's `layersPanelSections`, laid out as the map
/// studio's layers panel is.
///
/// It holds four sections:
///
/// 1. **The base maps**, as picture cards, one choice.
/// 2. **The enrichments**, as switches, each on or off by itself, the points
///    of interest left to their own panel (`PoiPanel`).
/// 3. **The overlays**, as picture cards, one choice across every category,
///    shown one category at a time behind a segmented control where two or
///    more categories hold an overlay. The panel opens on the category of the
///    overlay selected, else the first, and holds the category the reader
///    picks for as long as it lives.
/// 4. **The time**, where the host offers it, [offersTime]: a slider spanning
///    the forecast window an hour a stop, which pins the moment the map's
///    time-aware overlays show.
///
/// ```dart
/// LayersPanel(
///   selection: layers,
///   thumbnail: (choice, slug) => AssetImage('layers/$slug.webp'),
///   offersTime: true,
///   onLockedTap: (slug) => showPlans(slug),
/// )
/// ```
///
/// It lists what [selection] holds and drives it, a press asking the
/// selection's command for its card or its switch (`layersPanelPress`), which
/// drives the map. A card shows the picture [thumbnail] hands for its entry,
/// and its name alone where it hands none. An entry [isLocked] names out of
/// the viewer's reach shows its lock in place of its tick, and a press on it
/// selects nothing and is handed to [onLockedTap], for the app's own notice.
/// A redraw that changes no card or switch, a sibling's press or the host's
/// own redraw, draws none of them again.
///
/// The time is offered by the host alone: the Tile API refuses a publishable
/// key or a share token a stamped tile asked more than 15 minutes from the
/// moment it arrives, unless the organization's overlay time control allows
/// it, so a slider offered without it would pin instants that draw nothing.
/// The slider is laid out afresh around the zone's clock each time the panel
/// draws (`package:clock`), so a host that pins or replays time moves the
/// window with it and the panel keeps no timer. Its thumb stands at the
/// instant the selection pins, its track is filled from the clock's reading
/// to it, its ticks mark every day with the days two back, the reading, two
/// ahead and five ahead labelled, and a line above it reads the thumb's
/// moment in the device's time zone, then its distance from the clock's
/// reading. A release pins the instant of its stop, `setInstant`, and a
/// release on the clock's reading pins none, so the map follows the clock
/// again. A clock whose window would reach past the instants a `DateTime`
/// holds holds the slider, under `layers.timeUnavailable`. Its caption is
/// `layers.timeHint`, `layers.timeKeyboard` once a hardware keyboard is in
/// use, and `layers.timeNote`.
///
/// Every word is the scope's, each replaced by [strings] where it names the
/// word's path, a counted word by a template whose placeholder takes the
/// count: the headings and the time's words its `layers` section's, and each
/// terrain, category and overlay by the name the catalogue gives it in the
/// scope's language, else in English, else by its slug.
final class LayersPanel extends StatefulWidget {
  /// The picker of [selection].
  const LayersPanel({
    super.key,
    required this.selection,
    this.isLocked,
    this.onLockedTap,
    this.thumbnail,
    this.offersTime = false,
    this.strings,
  });

  /// The selection the picker lists and drives, the app's to build and to
  /// close.
  final LayersSelectionEngine selection;

  /// Whether an entry, by its slug, is out of the viewer's reach, or `null`
  /// for none.
  final bool Function(String slug)? isLocked;

  /// Called with the slug of each locked entry pressed.
  final void Function(String slug)? onLockedTap;

  /// The picture a card shows for an entry, by the choice its section makes,
  /// `LayersPanelChoice.terrain` or `LayersPanelChoice.overlay`, and its slug,
  /// or `null` for its name alone.
  final ImageProvider<Object>? Function(LayersPanelChoice choice, String slug)?
  thumbnail;

  /// Whether the host offers the time, which adds the time section.
  final bool offersTime;

  /// Words replacing the scope's, keyed by their path, `layers.terrain`; a
  /// counted word's by a template, `in {count} h`.
  final Map<String, String>? strings;

  @override
  State<LayersPanel> createState() => _LayersPanelState();
}

final class _LayersPanelState extends State<LayersPanel> {
  EngineListenable<LayersSelection>? _held;

  /// Each card and switch the panel drew, so a redraw that changes none draws
  /// none again (`panel-rows`).
  final PanelRowCache _rows = PanelRowCache();

  /// The overlays' category the reader picked last, or `null` for none.
  String? _picked;

  @override
  void initState() {
    super.initState();
    _held = EngineListenable<LayersSelection>(widget.selection);
  }

  @override
  void didUpdateWidget(LayersPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.selection, widget.selection)) {
      _held?.dispose();
      _held = EngineListenable<LayersSelection>(widget.selection);
    }
  }

  @override
  void dispose() {
    _held?.dispose();
    super.dispose();
  }

  void _press(LayersPanelChoice choice, LayersPanelRow row) {
    final press = layersPanelPress(choice, row);
    if (press.isLocked) {
      widget.onLockedTap?.call(press.slug);
      return;
    }
    final selection = widget.selection;
    switch (press.choice) {
      case LayersPanelChoice.terrain:
        selection.setTerrain(press.slug);
      case LayersPanelChoice.overlay:
        selection.setOverlay(press.slug);
      case LayersPanelChoice.enrichment:
        selection.toggleEnrichment(press.slug);
      case LayersPanelChoice.time || null:
        break;
    }
  }

  void _pick(String category) {
    if (category == _picked) return;
    setState(() => _picked = category);
  }

  /// Pins what a release of the time slider's thumb on [value] of [window]
  /// commits, and nothing on a track of no instant.
  void _release(TimeSliderWindow window, int value) {
    if (timeSliderRelease(window, value) case final release?) {
      widget.selection.setInstant(release.pin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final held = _held;
    if (held == null) return const SizedBox.shrink();
    final scope = MountayaScope.of(context);
    return ValueListenableBuilder<LayersSelection>(
      valueListenable: held,
      builder: (context, selection, _) {
        final sections = layersPanelSections(
          selection,
          scope.language,
          isLocked: widget.isLocked,
          picked: _picked,
          offersTime: widget.offersTime,
        );
        final locked = scopeWord(context, 'layers.locked', widget.strings);
        _rows.retain({
          for (final section in sections)
            for (final row in section.rows) (section.choice, row.slug),
        });
        return PanelSurface(
          title: scopeWord(context, 'controls.layers', widget.strings),
          children: [
            for (final section in sections)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: switch (section.choice) {
                  LayersPanelChoice.terrain => [
                    PanelHeading(
                      text: scopeWord(
                        context,
                        section.heading.word,
                        widget.strings,
                      ),
                    ),
                    _CardGrid(
                      section: section,
                      locked: locked,
                      rows: _rows,
                      thumbnail: widget.thumbnail,
                      onPressed: _press,
                    ),
                  ],
                  LayersPanelChoice.enrichment => [
                    PanelHeading(
                      text: scopeWord(
                        context,
                        section.heading.word,
                        widget.strings,
                      ),
                    ),
                    for (final row in section.rows)
                      _rows.row(
                        (section.choice, row.slug),
                        (row: row, locked: locked),
                        () => PanelSwitchRow(
                          key: ValueKey((section.choice, row.slug)),
                          label: row.label,
                          isOn: row.isChecked,
                          isLocked: row.mark == LayersPanelMark.lock,
                          lockedLabel: locked,
                          onTap: () => _press(section.choice, row),
                        ),
                      ),
                  ],
                  LayersPanelChoice.overlay => [
                    PanelHeading(
                      text: scopeWord(
                        context,
                        section.heading.word,
                        widget.strings,
                      ),
                    ),
                    if (section.categories.length >= 2) ...[
                      PanelSegments(
                        categories: section.categories,
                        open: section.category,
                        onSelected: _pick,
                      ),
                      const SizedBox(height: _cardGap),
                    ],
                    _CardGrid(
                      section: section,
                      locked: locked,
                      rows: _rows,
                      thumbnail: widget.thumbnail,
                      onPressed: _press,
                    ),
                  ],
                  LayersPanelChoice.time => [
                    _TimeSection(
                      heading: scopeWord(
                        context,
                        section.heading.word,
                        widget.strings,
                      ),
                      selection: selection,
                      strings: widget.strings,
                      onReleased: _release,
                    ),
                  ],
                },
              ),
          ],
        );
      },
    );
  }
}

/// The cards of a [section]'s rows, `ElementLayout.panelLayerCardColumns` a row, or nothing where
/// the section holds none.
///
/// Each card shows the picture [thumbnail] hands at the height the panel's layout states, Geo's
/// `panelLayoutOf`, read from the frame the grid stands in, and is drawn again only where one of
/// its values changed.
final class _CardGrid extends StatelessWidget {
  const _CardGrid({
    required this.section,
    required this.locked,
    required this.rows,
    required this.thumbnail,
    required this.onPressed,
  });

  /// The section whose rows the cards show, in the order they read.
  final LayersPanelSection section;

  /// The word a locked card is read out with.
  final String locked;

  /// The cards the panel drew last, each handed back where it is drawn from equal values.
  final PanelRowCache rows;

  /// The picture a card shows for an entry, [LayersPanel.thumbnail].
  final ImageProvider<Object>? Function(LayersPanelChoice choice, String slug)?
  thumbnail;

  /// Called with the section's choice and the row of each card pressed.
  final void Function(LayersPanelChoice choice, LayersPanelRow row) onPressed;

  @override
  Widget build(BuildContext context) {
    if (section.rows.isEmpty) return const SizedBox.shrink();
    final choice = section.choice;
    final pictureHeight =
        PanelFrame.maybeOf(context)?.pictureHeight ??
        ElementLayout.panelPictureHeight;
    final cards = [
      for (final row in section.rows)
        if (thumbnail?.call(choice, row.slug) case final picture)
          rows.row(
            (choice, row.slug),
            (
              row: row,
              picture: picture,
              locked: locked,
              pictureHeight: pictureHeight,
            ),
            () => PanelCard(
              key: ValueKey((choice, row.slug)),
              label: row.label,
              isChecked: row.isChecked,
              picture: picture,
              pictureHeight: pictureHeight,
              minHeight: ElementLayout.panelLayerCardHeight,
              isLocked: row.mark == LayersPanelMark.lock,
              lockedLabel: locked,
              onTap: () => onPressed(choice, row),
            ),
          ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) => PanelCardGrid(
        columns: ElementLayout.panelLayerCardColumns,
        children: cards,
      ),
    );
  }
}

/// The time section of a layers panel: its [heading], its caption and the slider laid out around
/// the zone's clock, held under `layers.timeUnavailable` where the track holds no instant.
final class _TimeSection extends StatelessWidget {
  const _TimeSection({
    required this.heading,
    required this.selection,
    required this.strings,
    required this.onReleased,
  });

  /// The section's heading, in the scope's words or the app's.
  final String heading;

  /// The selection whose instant the slider holds.
  final LayersSelection selection;

  /// The app's words, [LayersPanel.strings].
  final Map<String, String>? strings;

  /// Called with each stop of the track a reader lets the thumb go on.
  final void Function(TimeSliderWindow window, int value) onReleased;

  @override
  Widget build(BuildContext context) {
    final scope = MountayaScope.of(context);
    final tokens = MountayaScope.tokensOf(context);
    final dimmed = tokenColor(tokens.dimmed, MountayaScope.schemeOf(context));
    String word(String path) => scopeWord(context, path, strings);
    final window = timeSliderWindow(clock.now());
    final isHeld = window.start == null;
    final unavailable = word('layers.timeUnavailable');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: PanelHeading(text: heading)),
            if (isHeld)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Glyph(
                  name: 'locked',
                  size: _lockSize,
                  color: dimmed,
                  label: unavailable,
                ),
              ),
          ],
        ),
        _TimeCaption(
          hint: word('layers.timeHint'),
          keyboard: word('layers.timeKeyboard'),
          note: word('layers.timeNote'),
          color: dimmed,
        ),
        if (isHeld)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              unavailable,
              style: TextStyle(color: dimmed, fontSize: 12),
            ),
          ),
        const SizedBox(height: 8),
        TimeSlider(
          window: window,
          value: window.valueAt(selection.instant),
          label: heading,
          readout: (value) => _readout(scope, window, value),
          tickWord: word,
          onReleased: (value) => onReleased(window, value),
        ),
      ],
    );
  }

  /// What the time slider reads at [value] of [window]: its moment in the
  /// device's time zone, written by the locale services, then ` · `, then
  /// its offset from the clock's reading, or the offset alone on a track of
  /// no instant.
  String _readout(ElementsScope scope, TimeSliderWindow window, int value) {
    final readout = timeSliderReadout(window, value);
    final offset = _offset(scope, readout);
    final instant = readout.instant;
    if (instant == null) return offset;
    return '${localeMomentText(instant.toLocal(), scope.locale)} · $offset';
  }

  /// The words of [readout]'s offset: a word, or a counted word taking its
  /// count, the app's template where [LayersPanel.strings] names one.
  String _offset(ElementsScope scope, TimeSliderReadout readout) {
    final path = readout.word;
    final count = readout.count;
    if (count == null) return strings?[path] ?? scope.word(path);
    return countedScopeWord(scope, path, count, strings) ?? scope.word(path);
  }
}

/// The time section's caption: [hint], then [keyboard] once a hardware
/// keyboard is in use, which Flutter's traditional focus highlight says, then
/// [note], in [color].
final class _TimeCaption extends StatefulWidget {
  const _TimeCaption({
    required this.hint,
    required this.keyboard,
    required this.note,
    required this.color,
  });

  final String hint;
  final String keyboard;
  final String note;
  final Color color;

  @override
  State<_TimeCaption> createState() => _TimeCaptionState();
}

final class _TimeCaptionState extends State<_TimeCaption> {
  bool _isKeyboardInUse = _isTraditional(FocusManager.instance.highlightMode);

  static bool _isTraditional(FocusHighlightMode mode) =>
      mode == FocusHighlightMode.traditional;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_modeChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_modeChanged);
    super.dispose();
  }

  void _modeChanged(FocusHighlightMode mode) {
    final inUse = _isTraditional(mode);
    if (inUse == _isKeyboardInUse || !mounted) return;
    setState(() => _isKeyboardInUse = inUse);
  }

  @override
  Widget build(BuildContext context) => Text(
    [
      widget.hint,
      if (_isKeyboardInUse) widget.keyboard,
      widget.note,
    ].where((part) => part.isNotEmpty).join(' '),
    style: TextStyle(color: widget.color, fontSize: 12),
  );
}
