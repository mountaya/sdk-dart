import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart' show RequestOptions;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../map/contracts/camera_fit.dart';
import '../../map/contracts/camera_target.dart';
import '../../map/contracts/map_exception.dart';
import '../../map/contracts/map_state.dart';
import '../../map/engines/map_engine.dart';
import '../engines/engine_listenable.dart';
import '../rules/scope_word.dart';
import '../rules/token_color.dart';
import '../rules/touch_target.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// The narrowest the control is laid out, in logical pixels.
const double _minWidth = 280;

/// The widest the control is laid out, in logical pixels.
const double _maxWidth = 400;

/// The tallest the rows are laid out before they scroll, in logical pixels.
const double _rowsMaxHeight = 320;

/// The height a chip, the retry and the scope's row are drawn at, inside a hit area the touch
/// target high, in logical pixels.
const double _chipHeight = 32;

/// A search box over Mountaya's unified search with its results under it: the box, the filters,
/// the scope to the visible area, a line for each branch that failed with its retry, the rows
/// with their second lines, and the empty state.
///
/// ```dart
/// Stack(children: [
///   MapView(engine: map),
///   Positioned(left: 16, top: 16, child: SearchControl(map: map)),
/// ])
/// ```
///
/// It renders a [SearchEngine], read through `asValueListenable()`: the engine waits for the
/// typing to pause, asks one request per branch, abandons a round a later one replaced, falls back
/// from the visible area once where it found nothing there, asks again as the camera of its map
/// rests, and never shows rows answering another query than the one in the box. The engine is the
/// app's where it hands [engine], built with its fetch, its configuration and its scope, which the
/// control's own arguments leave as they are, and closed by the app. Where it hands none, the
/// control builds its own, as the native SDKs' controls do: it asks the Data API through [fetch]
/// where the app hands one, and through the client of [map] otherwise, as the map's content does,
/// each round asking [targets] in [language], the scope's language as the Data API spells it
/// unless the app names another, under [limit], the API's own cap unless the app states one, a
/// row's title and second line worded by [wording], its units standing over [units] for the second
/// line where it states some; it starts with an empty query and confined to the visible area of
/// [map], where a `SearchEngine` the app builds starts free of it, and the control closes it as it
/// goes. With no map it confines nothing. With no engine, no fetch and no map it is inert, a box
/// that answers nothing.
///
/// [query] and [isConfined] hand the box's text and its scope to the app where it holds them, each
/// a controlled pair with [onQueryChanged] and [onIsConfinedChanged]: the box keeps each in step
/// with the engine both ways, an edit or a toggle telling its handler and the engine at once, and a
/// value the app hands, at first and on each change, told to the engine, a scope with no map
/// confining nothing. Where the app holds neither, the box shows the engine's own.
///
/// The control tells the engine what the reader types, whether the list is shown, and the camera
/// of [map] as it moves, and the box follows the engine's query, the one the app sets through
/// `SearchEngine.setQuery` included. The list shows while the focus stands in the control, in the
/// box or on what the list shows, over a query the reader has not dismissed, so a hardware
/// keyboard walks from the box to the rows. Its rows come from Geo's `searchListState` under the
/// filter chosen,
/// the runs of a title the query matched set strong, every figure stated in [units], the scope's
/// locale in metric unless the app hands others. With a map the list offers the scope to the
/// visible area as a toggle, which confines the engine or frees it; with none it confines nothing
/// and shows no toggle. Picking a row dismisses the list, leaves the box, and moves the map's
/// camera onto the row, framing its extent or flying to its point (`pickTarget`), at once where the
/// reader turned animations off (`MediaQuery.disableAnimationsOf`), then draws it in the map's
/// search highlight, in the scope's `accent` token; a row that marks nothing takes the mark of the
/// pick before down. The control takes its map's search highlight down as it leaves or is handed
/// another map. [onSelected] stands in for the whole pick, for an app that routes a pick its own
/// way, and [onError] is handed each failure of a branch's request of the control's own engine,
/// once, as the list shows its line; an engine the app hands tells its failures to its own
/// configuration's `onError`, and the list shows the line either way. [enabled] false lets nothing
/// be typed into the box and nothing in it be pressed.
///
/// The box, its clear button, every chip, the retry and each row are the platform's touch target
/// high, 48 density-independent pixels on Android and 44 points on iOS (`touchTarget`), a chip
/// drawn 32 logical pixels high inside its hit area, and each is pressed from a hardware keyboard
/// too, Tab moving the focus onto it and Enter or Space pressing it.
///
/// Its words are the scope's `search` and `profile` sections, each replaced by [strings] where it
/// names the word's path, and its colours the scope's tokens. Its status line, the failure, the
/// emptiness or the count of rows, is a live region assistive technologies read as it changes.
final class SearchControl extends StatefulWidget {
  /// A search box rendering [engine], the app's, or an engine of its own over [map]'s client
  /// where the app hands none, over the visible area of [map], its text [query] and its scope
  /// [isConfined] where the app holds them.
  const SearchControl({
    super.key,
    this.engine,
    this.map,
    this.query,
    this.onQueryChanged,
    this.isConfined,
    this.onIsConfinedChanged,
    this.targets = searchSectionOrder,
    this.language,
    this.limit,
    this.units,
    this.wording,
    this.fetch,
    this.enabled = true,
    this.onSelected,
    this.onError,
    this.strings,
  });

  /// The search the box renders and drives, the app's to build and to close; where `null`, the
  /// control builds its own over [map]'s client and closes it as it goes.
  final SearchEngine? engine;

  /// The map whose visible area the search reads and on which a pick is shown, or `null` for none;
  /// the control's own engine asks the Data API through its client.
  final MapEngine? map;

  /// The text in the box, held by the app where it hands one and told to the engine at first and
  /// on each change, the engine's own query where `null`.
  final String? query;

  /// Called with each text the reader types or clears, the box's query, which the engine is told
  /// at once.
  final ValueChanged<String>? onQueryChanged;

  /// Whether a round is confined to the visible area of [map], held by the app where it hands one
  /// and told to the engine at first and on each change, no map confining nothing; the engine's
  /// own where `null`, which the control's own engine starts confined.
  final bool? isConfined;

  /// Called with each toggle of the scope to the visible area, the confinement the reader
  /// chose, which the engine is told at once.
  final ValueChanged<bool>? onIsConfinedChanged;

  /// The branches each round of the control's own engine asks, their sections rendering in this
  /// order; an engine the app hands asks its own.
  final List<data_schema.SearchTarget> targets;

  /// The language a round of the control's own engine asks the Data API to answer in, the scope's
  /// as the Data API spells it where `null`.
  final data_schema.Language? language;

  /// The cap a round of the control's own engine asks each branch for, the API's own where `null`.
  final SearchLimit? limit;

  /// The units every figure of a row is stated in, the scope's locale in metric where `null`.
  final UnitPreferences? units;

  /// How a row's title and second line are worded by the control's own engine: the words the wire's
  /// values read as, and units standing over [units] for the second line where it states some; the
  /// wire's values in English titles where `null`.
  ///
  /// An engine the app hands words its own.
  final SearchWording? wording;

  /// How the control's own engine reaches the Data API, in place of the client of [map], where the
  /// app hands one: its own transport, cache or test double.
  ///
  /// An engine the app hands asks through its own.
  final SearchFetch? fetch;

  /// Whether the box may be typed into and what the list shows pressed.
  final bool enabled;

  /// Called with a picked row in place of moving and marking the map, where the app hands
  /// one.
  final void Function(SearchRow row)? onSelected;

  /// Called with each failure of a branch's request of the control's own engine, once, as the list
  /// shows a line for it.
  ///
  /// The control's own engine tells it through its configuration's `onError`, the one place the
  /// search decides when a failure is told; an engine the app hands tells its own configuration's,
  /// and never this one.
  final ValueChanged<Object>? onError;

  /// Words replacing the scope's, keyed by their path, `search.placeholder`.
  final Map<String, String>? strings;

  @override
  State<SearchControl> createState() => _SearchControlState();
}

final class _SearchControlState extends State<SearchControl> {
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode(debugLabel: 'SearchControl');

  /// The focus standing anywhere in the control, the box or what the list shows, which keeps the
  /// list shown; it takes no focus itself.
  final FocusNode _within = FocusNode(
    debugLabel: 'SearchControl.within',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// The engine the control renders: the app's, or the control's own.
  SearchEngine? _engine;

  /// The engine the control built itself, which it closes, `null` while it renders the app's.
  SearchEngine? _own;

  ValueListenable<SearchSnapshot>? _snapshots;
  StreamSubscription<SearchSnapshot>? _engineFollow;
  StreamSubscription<MapState>? _cameraFollow;
  MapViewport? _viewport;
  SearchFilter _filter = SearchFilter.all;
  bool _isDismissed = false;
  bool _isShown = false;

  @override
  void initState() {
    super.initState();
    _focus
      ..canRequestFocus = widget.enabled
      ..addListener(_focusChanged);
    _within.addListener(_syncOpen);
    _adopt(widget.engine);
    _follow(widget.map);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _configure();
  }

  @override
  void didUpdateWidget(SearchControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.engine, widget.engine)) {
      _engine?.setOpen(false);
      _adopt(widget.engine);
      _viewport = null;
      _follow(widget.map);
      _syncOpen();
    } else {
      if (!identical(oldWidget.map, widget.map)) {
        oldWidget.map?.setSearchHighlight(null);
        _follow(widget.map);
      }
      if (widget.query case final query? when query != oldWidget.query) {
        _engine?.setQuery(query);
        _showQuery(query);
      }
      if (widget.isConfined case final confined?
          when confined != oldWidget.isConfined) {
        setState(() => _engine?.setConfined(widget.map != null && confined));
      }
    }
    _configure();
    if (oldWidget.enabled != widget.enabled) {
      _focus.canRequestFocus = widget.enabled;
      if (!widget.enabled) _focus.unfocus();
    }
  }

  @override
  void dispose() {
    _engine?.setOpen(false);
    widget.map?.setSearchHighlight(null);
    final follow = _cameraFollow;
    _cameraFollow = null;
    if (follow != null) unawaited(follow.cancel());
    final told = _engineFollow;
    _engineFollow = null;
    if (told != null) unawaited(told.cancel());
    _own?.close();
    _own = null;
    _focus
      ..removeListener(_focusChanged)
      ..dispose();
    _within
      ..removeListener(_syncOpen)
      ..dispose();
    _text.dispose();
    super.dispose();
  }

  /// Renders [engine], the app's, or an engine of the control's own where it is `null`, closing
  /// the control's own it no longer renders, and tells it the query the app holds; [_follow] tells
  /// it the scope.
  ///
  /// The control's own engine starts with the app's query, or none, and confined to the visible
  /// area of the map, or as the app's scope says; with no map it confines nothing.
  void _adopt(SearchEngine? engine) {
    final SearchEngine rendered;
    if (engine != null) {
      _own?.close();
      _own = null;
      rendered = engine;
    } else {
      rendered = _own ??= SearchEngine(
        query: widget.query ?? '',
        camera: _viewportOf(widget.map?.state),
        isConfined: widget.map != null && (widget.isConfined ?? true),
      );
    }
    if (widget.query case final query?) rendered.setQuery(query);
    _engine = rendered;
    _snapshots = rendered.asValueListenable();
    final previous = _engineFollow;
    if (previous != null) unawaited(previous.cancel());
    _engineFollow = rendered.subscribe().listen(_snapshotted);
    _showQuery(rendered.query);
  }

  /// Hands the control's own engine what its rounds ask: the Data API through the app's fetch, else
  /// the map's client, the branches, the language and the cap the app states, the words and the
  /// units its rows are worded in, and the relay to [SearchControl.onError].
  ///
  /// An engine asks again only where what a round asks changed, so this runs on every change.
  void _configure() {
    final own = _own;
    if (own == null) return;
    final scope = MountayaScope.of(context);
    final map = widget.map;
    final words = widget.wording ?? const SearchWording();
    own.configure(
      SearchConfiguration(
        fetch:
            widget.fetch ??
            (map == null
                ? null
                : (input, signal) => map.client.data.search(
                    input: input,
                    options: RequestOptions(signal: signal),
                  )),
        language: widget.language ?? dataLanguageFor(scope.language),
        limit: widget.limit,
        targets: widget.targets,
        wording: SearchWording(
          units:
              words.units ??
              widget.units ??
              UnitPreferences(language: scope.locale),
          resolveLabel: words.resolveLabel,
        ),
        // A tear-off of one method of this State equals every other, so the configuration stays
        // equal across rebuilds and the relay reads the handler drawn last.
        onError: _relayError,
      ),
    );
  }

  /// Hands [error], a failure of a branch's request the control's own engine tells once, to the
  /// handler the control was drawn with last.
  void _relayError(Object error) => widget.onError?.call(error);

  /// Reads each state of the engine: the box takes the query the engine holds where the app set
  /// another.
  void _snapshotted(SearchSnapshot _) {
    if (!mounted) return;
    final engine = _engine;
    if (engine != null) _showQuery(engine.query);
  }

  /// Writes [query] in the box where it holds other text, the caret at its end.
  void _showQuery(String query) {
    if (_text.text == query) return;
    _text.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _syncOpen();
  }

  /// Follows [map]'s camera into the engine, the camera it holds now first, the scope the app
  /// holds told with it, and confines nothing where there is no map.
  void _follow(MapEngine? map) {
    final previous = _cameraFollow;
    _cameraFollow = null;
    if (previous != null) unawaited(previous.cancel());
    if (map == null) {
      _tellCamera(null);
      _engine?.setConfined(false);
      return;
    }
    if (widget.isConfined case final confined?) _engine?.setConfined(confined);
    _tellCamera(map.state);
    _cameraFollow = map.subscribe().listen(_tellCamera);
  }

  /// Tells the engine the camera [state] holds, where it moved.
  void _tellCamera(MapState? state) {
    final viewport = _viewportOf(state);
    if (viewport == _viewport && _viewport != null) return;
    _viewport = viewport;
    _engine?.setCamera(viewport);
  }

  void _focusChanged() {
    if (_focus.hasFocus) _isDismissed = false;
    _syncOpen();
  }

  /// Whether the list shows, as Geo's `isSearchListShown` reads the control's focus, its query
  /// and the reader's dismissal.
  bool get _isListShown => isSearchListShown(
    hasFocus: _within.hasFocus,
    query: _text.text,
    isDismissed: _isDismissed,
  );

  /// Tells the engine whether the list is looked at, and draws again where it changed.
  void _syncOpen() {
    final shown = _isListShown;
    if (shown == _isShown) return;
    if (mounted) setState(() => _isShown = shown);
    _engine?.setOpen(shown);
  }

  void _typed(String text) {
    _isDismissed = false;
    widget.onQueryChanged?.call(text);
    _engine?.setQuery(text);
    _syncOpen();
  }

  void _clear() {
    _text.clear();
    _typed('');
  }

  void _confine(bool confined) {
    widget.onIsConfinedChanged?.call(confined);
    setState(() => _engine?.setConfined(confined));
  }

  void _select(SearchRow row) {
    _isDismissed = true;
    _within.unfocus();
    _syncOpen();
    if (widget.onSelected case final onSelected?) {
      onSelected(row);
      return;
    }
    final map = widget.map;
    if (map == null) return;
    final pick = pickTarget(row.payload);
    final jumps = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    try {
      switch (pick.camera) {
        case SearchPickFit(:final bounds):
          map.fitBounds(
            bounds,
            CameraFit(duration: jumps ? Duration.zero : null),
          );
        case SearchPickFly(:final center, :final zoom):
          final target = CameraTarget(center: center, zoom: zoom);
          if (jumps) {
            map.jump(target);
          } else {
            map.fly(target);
          }
        default:
          break;
      }
    } on MapException {
      // A camera the map refuses stays where it is; the pick is still marked.
    }
    map.setSearchHighlight(
      pick.mark,
      accent: themeTokenValue(
        MountayaScope.tokensOf(context).accent,
        MountayaScope.schemeOf(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final engine = _engine;
    if (engine == null) return const SizedBox.shrink();
    final scope = MountayaScope.of(context);
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final words = _Words(scope, widget.strings);
    final target = touchTarget(defaultTargetPlatform);
    final control = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: _minWidth,
        maxWidth: _maxWidth,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SearchField(
            controller: _text,
            focusNode: _focus,
            words: words,
            tokens: tokens,
            scheme: scheme,
            target: target,
            enabled: widget.enabled,
            onChanged: _typed,
            onCleared: _clear,
          ),
          if ((_isShown, _snapshots) case (true, final snapshots?))
            // A press in the list is no press outside the box, so a pointer leaves the box its
            // focus as it presses a chip or a row.
            TextFieldTapRegion(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ValueListenableBuilder<SearchSnapshot>(
                  valueListenable: snapshots,
                  builder: (context, snapshot, _) => _SearchList(
                    list: searchListState(snapshot, _filter),
                    isSearching: snapshot.isSearching,
                    filter: _filter,
                    isConfined: widget.map == null ? null : engine.isConfined,
                    words: words,
                    tokens: tokens,
                    scheme: scheme,
                    units:
                        widget.units ?? UnitPreferences(language: scope.locale),
                    target: target,
                    enabled: widget.enabled,
                    onFilterChanged: (filter) =>
                        setState(() => _filter = filter),
                    onConfinedChanged: _confine,
                    onRetry: engine.retry,
                    onSelected: _select,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return Focus(focusNode: _within, child: control);
  }
}

/// The camera a round reads off a map's state: its centre and its zoom, or `null` for no map.
MapViewport? _viewportOf(MapState? state) => switch (state) {
  final MapState held => MapViewport(
    center: held.camera.center,
    zoom: held.camera.zoom,
  ),
  null => null,
};

/// The words a search control reads: the app's where it names them, the scope's otherwise.
final class _Words {
  const _Words(this.scope, this.strings);

  final ElementsScope scope;
  final Map<String, String>? strings;

  String call(String path) => strings?[path] ?? scope.word(path);

  /// What the status line announces: the failure, the emptiness or the count of rows, and nothing
  /// where it announces none.
  String status(SearchListStatus? status) {
    if (status == null) return '';
    final path = 'search.${status.key}';
    final count = status.count;
    if (count == null) return call(path);
    return countedScopeWord(scope, path, count, strings) ?? '';
  }

  /// The word a filter's chip reads.
  String filter(SearchFilter filter) => call(switch (filter) {
    SearchFilter.all => 'search.categoryAll',
    SearchFilter.itineraries => 'search.categoryItineraries',
    SearchFilter.places => 'search.categoryPlaces',
    SearchFilter.zones => 'search.categoryZones',
  });
}

/// The search box: a glyph, the field, and the clear button while there is text to clear, on a
/// chip of the control's ground, the touch target high, its clear button the touch target across.
final class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.words,
    required this.tokens,
    required this.scheme,
    required this.target,
    required this.enabled,
    required this.onChanged,
    required this.onCleared,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final _Words words;
  final ElementTokens tokens;
  final ThemeScheme scheme;
  final double target;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    final foreground = tokenColor(tokens.controlFg, scheme);
    final dimmed = tokenColor(tokens.dimmed, scheme);
    final style = DefaultTextStyle.of(
      context,
    ).style.copyWith(color: foreground, fontSize: 15);
    final shadow = themeTokenValue(tokens.controlShadow, scheme);
    return Container(
      constraints: BoxConstraints(minHeight: target),
      padding: const EdgeInsetsDirectional.only(start: 12),
      decoration: BoxDecoration(
        color: tokenColor(tokens.controlBg, scheme),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          if (shadow.isNotEmpty)
            BoxShadow(
              color: hexColor(shadow.first),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
        ],
      ),
      child: Row(
        children: [
          Glyph(name: 'search', size: 18, color: dimmed),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              label: words('search.label'),
              textField: true,
              enabled: enabled,
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, field) => Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [
                    if (value.text.isEmpty)
                      ExcludeSemantics(
                        child: Text(
                          words('search.placeholder'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style.copyWith(color: dimmed),
                        ),
                      ),
                    ?field,
                  ],
                ),
                child: EditableText(
                  controller: controller,
                  focusNode: focusNode,
                  readOnly: !enabled,
                  style: style,
                  cursorColor: tokenColor(tokens.accent, scheme),
                  backgroundCursorColor: dimmed,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.search,
                  textCapitalization: TextCapitalization.none,
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : Semantics(
                    button: true,
                    enabled: enabled,
                    label: words('search.clear'),
                    excludeSemantics: true,
                    onTap: enabled ? onCleared : null,
                    child: TapTarget(
                      onTap: onCleared,
                      enabled: enabled,
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox.square(
                        dimension: target,
                        child: Center(
                          child: Glyph(
                            name: 'close',
                            size: 14,
                            color: foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// What shows under the box: the filter chips, the scope to the visible area where there is a
/// map, the note of a fall back, a line for each failed branch with its retry, the rows, the bar of
/// a round in flight and the empty state, on a panel's surface.
final class _SearchList extends StatelessWidget {
  const _SearchList({
    required this.list,
    required this.isSearching,
    required this.filter,
    required this.isConfined,
    required this.words,
    required this.tokens,
    required this.scheme,
    required this.units,
    required this.target,
    required this.enabled,
    required this.onFilterChanged,
    required this.onConfinedChanged,
    required this.onRetry,
    required this.onSelected,
  });

  final SearchListState list;
  final bool isSearching;
  final SearchFilter filter;
  final bool? isConfined;
  final _Words words;
  final ElementTokens tokens;
  final ThemeScheme scheme;
  final UnitPreferences units;
  final double target;
  final bool enabled;
  final ValueChanged<SearchFilter> onFilterChanged;
  final ValueChanged<bool> onConfinedChanged;
  final VoidCallback onRetry;
  final ValueChanged<SearchRow> onSelected;

  @override
  Widget build(BuildContext context) {
    final panelFg = tokenColor(tokens.panelFg, scheme);
    final dimmed = tokenColor(tokens.dimmed, scheme);
    final accent = tokenColor(tokens.accent, scheme);
    final base = DefaultTextStyle.of(
      context,
    ).style.copyWith(color: panelFg, fontSize: 13);
    final status = words.status(list.status);
    return DefaultTextStyle(
      style: base,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tokenColor(tokens.panelBg, scheme),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tokenColor(tokens.panelBorder, scheme)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Each chip's hit area is the touch target high, which spaces the rows of chips.
            Wrap(
              spacing: 6,
              children: [
                for (final chip in SearchFilter.values)
                  _FilterChip(
                    label: words.filter(chip),
                    isSelected: chip == filter,
                    tokens: tokens,
                    scheme: scheme,
                    target: target,
                    enabled: enabled,
                    onTap: () => onFilterChanged(chip),
                  ),
              ],
            ),
            if (isConfined case final confined?)
              _ScopeToggle(
                label: words('search.viewportScope'),
                isOn: confined,
                tokens: tokens,
                scheme: scheme,
                target: target,
                enabled: enabled,
                onToggled: onConfinedChanged,
              ),
            if (list.hasFallbackNote)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Glyph(name: 'info', size: 14, color: dimmed),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        words('search.viewportFallback'),
                        style: base.copyWith(color: dimmed),
                      ),
                    ),
                  ],
                ),
              ),
            for (final _ in list.failed)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Glyph(name: 'error', size: 14, color: panelFg),
                    const SizedBox(width: 8),
                    // The elements' own word, never the API's message, which is
                    // English whatever the reader's language and stays on the
                    // error for the app's `onError`.
                    Expanded(child: Text(words('search.error'))),
                    Semantics(
                      button: true,
                      enabled: enabled,
                      child: TapTarget(
                        onTap: onRetry,
                        enabled: enabled,
                        minSize: Size(target, target),
                        borderRadius: BorderRadius.circular(4),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: _chipHeight,
                          ),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              words('search.retry'),
                              style: base.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (list.rows.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: _rowsMaxHeight),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: list.rows.length,
                    itemBuilder: (context, index) {
                      final row = list.rows[index];
                      return _SearchResultRow(
                        key: ValueKey(row.id),
                        row: row,
                        words: words,
                        units: units,
                        dimmed: dimmed,
                        target: target,
                        enabled: enabled,
                        onSelected: onSelected,
                      );
                    },
                  ),
                ),
              ),
            if (isSearching)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ExcludeSemantics(
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
            if (list.isNothingFound)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Glyph(name: 'search-empty', size: 20, color: dimmed),
                    const SizedBox(height: 4),
                    Text(
                      words('search.emptyTitle'),
                      style: base.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      words('search.emptyDescription'),
                      style: base.copyWith(color: dimmed),
                    ),
                  ],
                ),
              ),
            Semantics(
              liveRegion: true,
              label: status,
              child: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

/// One filter's chip, read as selected while it is the filter shown, drawn [_chipHeight] logical
/// pixels high inside a hit area the touch target across.
final class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.tokens,
    required this.scheme,
    required this.target,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final ElementTokens tokens;
  final ThemeScheme scheme;
  final double target;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    selected: isSelected,
    child: TapTarget(
      onTap: onTap,
      enabled: enabled,
      minSize: Size(target, target),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(minHeight: _chipHeight),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: tokenColor(
            isSelected ? tokens.controlBgHover : tokens.panelBg,
            scheme,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokenColor(tokens.panelBorder, scheme)),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: DefaultTextStyle.of(context).style.copyWith(
              color: tokenColor(
                isSelected ? tokens.accent : tokens.panelFg,
                scheme,
              ),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The scope to the visible area, a switch drawn with the scope's tokens on a row the touch
/// target high.
final class _ScopeToggle extends StatelessWidget {
  const _ScopeToggle({
    required this.label,
    required this.isOn,
    required this.tokens,
    required this.scheme,
    required this.target,
    required this.enabled,
    required this.onToggled,
  });

  final String label;
  final bool isOn;
  final ElementTokens tokens;
  final ThemeScheme scheme;
  final double target;
  final bool enabled;
  final ValueChanged<bool> onToggled;

  @override
  Widget build(BuildContext context) {
    final track = tokenColor(isOn ? tokens.accent : tokens.panelBorder, scheme);
    return Semantics(
      toggled: isOn,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? () => onToggled(!isOn) : null,
      child: TapTarget(
        onTap: () => onToggled(!isOn),
        enabled: enabled,
        borderRadius: BorderRadius.circular(4),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: target),
          child: Row(
            children: [
              Expanded(child: Text(label)),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 20,
                padding: const EdgeInsets.all(2),
                alignment: isOn
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: track,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: tokenColor(tokens.panelBg, scheme),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row of a search's list: its title, the runs the query matched set strong, and its second
/// line, pressed as a whole, the touch target high.
final class _SearchResultRow extends StatelessWidget {
  const _SearchResultRow({
    super.key,
    required this.row,
    required this.words,
    required this.units,
    required this.dimmed,
    required this.target,
    required this.enabled,
    required this.onSelected,
  });

  final SearchRow row;
  final _Words words;
  final UnitPreferences units;
  final Color dimmed;
  final double target;
  final bool enabled;
  final ValueChanged<SearchRow> onSelected;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final secondary = style.copyWith(color: dimmed, fontSize: 11);
    return Semantics(
      button: true,
      enabled: enabled,
      child: TapTarget(
        onTap: () => onSelected(row),
        enabled: enabled,
        borderRadius: BorderRadius.circular(4),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: target),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      for (final part in row.parts)
                        TextSpan(
                          text: part.text,
                          style: part.match
                              ? const TextStyle(fontWeight: FontWeight.w700)
                              : null,
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(fontSize: 14),
                ),
                if (row.secondary case final SearchRowSecondary line
                    when line is SearchRowText ||
                        line is SearchRowMetric ||
                        line is SearchRowCount)
                  _SecondaryLine(
                    secondary: line,
                    words: words,
                    units: units,
                    dimmed: dimmed,
                    style: secondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A search row's second line: its sentence; an itinerary's distance, then its ascent behind an
/// ascent's glyph; or a collection's count behind an itinerary's glyph.
final class _SecondaryLine extends StatelessWidget {
  const _SecondaryLine({
    required this.secondary,
    required this.words,
    required this.units,
    required this.dimmed,
    required this.style,
  });

  /// What the line states.
  final SearchRowSecondary secondary;

  /// The words the glyphs are labelled with.
  final _Words words;

  /// The units the figures are written in.
  final UnitPreferences units;

  /// The colour the glyphs are drawn in.
  final Color dimmed;

  /// The style the line is written in.
  final TextStyle style;

  @override
  Widget build(BuildContext context) => switch (secondary) {
    SearchRowText(:final text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    ),
    SearchRowMetric(:final distance, :final ascent) => Row(
      children: [
        Text('${formatDistance(distance, units)} ·', style: style),
        const SizedBox(width: 4),
        Glyph(
          name: 'ascent',
          size: 12,
          color: dimmed,
          label: words('profile.ascent'),
        ),
        const SizedBox(width: 4),
        Text(formatElevation(ascent?.toDouble(), units), style: style),
      ],
    ),
    SearchRowCount(:final itineraries) => Row(
      children: [
        Glyph(
          name: 'itinerary',
          size: 12,
          color: dimmed,
          label: words('search.categoryItineraries'),
        ),
        const SizedBox(width: 4),
        Text(
          itineraries == null
              ? ''
              : formatNumber(
                  itineraries.toDouble(),
                  units.language,
                  maximumFractionDigits: 0,
                ),
          style: style,
        ),
      ],
    ),
    _ => const SizedBox.shrink(),
  };
}
