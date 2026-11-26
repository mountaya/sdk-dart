import 'dart:async';

import 'package:mountaya_client/data_schema.dart' as data_schema;
import 'package:mountaya_client/mountaya_client.dart';

import '../../camera/contracts/map_viewport.dart';
import '../../geodesy/rules/geo_equals.dart';
import '../../state/contracts/engine.dart';
import '../../style/rules/trim_white_space.dart';
import '../contracts/search_configuration.dart';
import '../contracts/search_fetch.dart';
import '../contracts/search_limit.dart';
import '../contracts/search_pause.dart';
import '../contracts/search_query_change.dart';
import '../contracts/search_section.dart';
import '../contracts/search_section_state.dart';
import '../contracts/search_snapshot.dart';
import '../rules/enabled_targets.dart';
import '../rules/highlight_ranges.dart';
import '../rules/search_focus.dart';
import '../rules/search_query_change_of.dart';
import '../rules/search_section_of.dart';
import '../rules/search_viewport_bounds.dart';
import '../rules/shown_search_snapshot.dart';
import '../rules/unanswered_search_snapshot.dart';

/// How long a query goes unchanged before a search asks a round for it, unless
/// the search is given another pause (`geo.search.typing-pause`): the length
/// `SearchPause.standard` holds.
const Duration searchTypingPause = Duration(milliseconds: 150);

/// How long a camera rests before a search confined to the visible area asks
/// its round again, a pause that folds a gesture's moves into one round
/// (`geo.search.viewport-refresh`).
const Duration searchViewportRefreshPause = Duration(milliseconds: 350);

/// The whole of a search over the Data API: the typing pause, a request per
/// branch, the abandon of a round a later one replaced, the fall back from the
/// visible area, the refresh as the camera rests, and what a result list shows,
/// which a widget draws or a consumer with a list of their own reads as
/// [state].
///
/// - **A round waits for the typing to pause** (`geo.search.typing-pause`).
///   [setQuery] states what the reader typed, and a round is asked once it has
///   gone unchanged for the pause, 150 ms unless the engine is given another
///   `SearchPause`, a pause of zero asking as the query is typed and one below
///   zero no `SearchPause` at all; a query the engine starts with owes none,
///   being text typed before it existed. Until a round answers the query in
///   the box, [state] is the skeleton of the round it is owed, never rows
///   answering another query.
/// - **One request per branch, sections in one order**
///   (`geo.search.section-order`). A round asks one request per branch of its
///   configuration's targets, each enabling its branch alone under the round's
///   cap, and every section renders in the targets' order whatever order the
///   answers land in.
/// - **Only the latest round writes** (`geo.search.live-round`). A new query, a
///   change of the confinement, the language, the cap, the branches, whether
///   there is a fetch, or the language or the length system of the wording's
///   units, and a [retry], each start a fresh round that abandons the one in
///   flight, whose requests are aborted through their `AbortSignal` and whose
///   answers and failures land nowhere; each branch of the live round fills
///   its own section as it answers, a failed branch its own alone.
/// - **A confined round broadens once** (`geo.search.broaden`). A round
///   confined to the visible area whose every branch settled empty, with none
///   failed, asks once more everywhere and says it fell back, never twice and
///   never after a pan, and a round counts as settled only once the last round
///   it asks has answered.
/// - **A rest of the camera asks again** (`geo.search.viewport-refresh`).
///   While the list is open, the round confined and a query held, a camera
///   stated through [setCamera] asks the round again once it has rested
///   350 ms, the moves of one gesture folding into one round, which replaces
///   the rows in place with no section loading and never broadens.
///
/// A round is ranked around the camera's centre and confined to the box around
/// it where it is confined (`geo.search.focus`, `geo.search.viewport-bounds`),
/// and starts unconfined, a default the caller changes by [setConfined], as
/// the search control starts confined.
///
/// ```dart
/// final search = SearchEngine(
///   configuration: SearchConfiguration(
///     fetch: (input, signal) => mountaya.data.search(
///       input: input,
///       options: RequestOptions(signal: signal),
///     ),
///   ),
/// );
/// search.setQuery('chamonix');
/// ```
///
/// It asks as soon as it holds a question, a query its constructor is handed
/// included; one with no fetch is inert and shows every section settled with
/// nothing. It waits out its pauses with `dart:async`'s `Timer` and starts each
/// round in a microtask of the zone it was built in, so a test driving time
/// with `fake_async` drives it; a round's requests leave in the order of its
/// branches. [subscribe]'s stream is told a state only where it differs from the one
/// before it. A closed engine is inert: its pauses are cancelled, its requests
/// out aborted, nothing lands after it, and its state stays as it stood. The
/// engine is closed by whoever constructed it, and it closes no fetch it was
/// handed.
final class SearchEngine implements Engine<SearchSnapshot> {
  /// A search asking its rounds with [configuration], holding [query] already
  /// settled, so it owes no pause, reading [camera], its list open where
  /// [isOpen] says so and its rounds confined to the visible area where
  /// [isConfined] says so, which they are not by default.
  ///
  /// [pause] is the typing pause, and a pause of zero asks a round as the query
  /// is typed; [refreshPause] is the pause after the camera rests, and one
  /// below zero is none. It asks a round at once where it holds a query and a
  /// fetch.
  ///
  /// A typing pause below zero is no `SearchPause`, which `SearchPause.of`
  /// refuses before any engine is built (`geo.search.typing-pause`), as a cap
  /// outside 1 to `searchLimitMax` is no `SearchLimit`: a pause is a length of
  /// time, and one below zero is a search set up wrong rather than a wish to
  /// ask at once.
  SearchEngine({
    SearchConfiguration configuration = const SearchConfiguration(),
    String query = '',
    MapViewport? camera,
    bool isOpen = false,
    bool isConfined = false,
    SearchPause pause = SearchPause.standard,
    Duration refreshPause = searchViewportRefreshPause,
  }) : _asking = configuration,
       _typed = query,
       _settled = query,
       _viewport = camera,
       _open = isOpen,
       _confined = isConfined,
       _pause = pause.duration,
       _refreshPause = refreshPause.isNegative ? Duration.zero : refreshPause,
       _answered = _cleared(
         _listed(configuration.targets),
         trimWhiteSpace(query),
       ) {
    _state = _shown();
    _schedule();
  }

  final StreamController<SearchSnapshot> _states =
      StreamController<SearchSnapshot>.broadcast();

  /// What the engine asks its rounds with.
  SearchConfiguration _asking;

  /// The query in the box, as the reader typed it.
  String _typed;

  /// The query the typing pause last settled, as typed.
  String _settled;

  /// The camera a round reads.
  MapViewport? _viewport;

  /// Whether the result list is being looked at.
  bool _open;

  /// Whether a round is confined to the visible area.
  bool _confined;

  final Duration _pause;
  final Duration _refreshPause;

  /// The engine's own snapshot, which names the query the pause last settled.
  SearchSnapshot _answered;

  /// What a list shows for the query in the box, as [subscribe]'s stream was last told.
  SearchSnapshot _state = const SearchSnapshot(query: '');

  /// The typing pause running, or `null` for none.
  Timer? _pauseTimer;

  /// The pause after a rest of the camera running, or `null` for none.
  Timer? _refreshTimer;

  /// The round that writes, or `null` for none.
  _Round? _live;

  /// The retries asked for, each of which tells a round to run again.
  int _retries = 0;

  /// The rests that asked a round again.
  int _refreshes = 0;

  /// The identity of the round asked last, and the rest it was asked at: a
  /// round is a refresh only where the identity is the same and a rest moved
  /// the count on.
  _RoundKey? _lastKey;
  int _lastRefresh = 0;

  /// Whether the live round is a refresh, during which no section loads, so
  /// the busy flag is held for the length of the round.
  bool _isRefreshing = false;

  bool _closed = false;

  /// What a result list shows for the query in the box: the engine's answer
  /// where it answers that query, trimmed, and otherwise the skeleton of the
  /// round the query is owed, or every section settled with nothing where it
  /// owes none.
  @override
  SearchSnapshot get state => _state;

  /// Every change of [state], in order, as a broadcast stream: a listener is
  /// told the changes after it subscribes, never the state it subscribed on,
  /// so a reader takes [state] first.
  @override
  Stream<SearchSnapshot> subscribe() => _states.stream;

  /// The query in the box, as the reader typed it.
  String get query => _typed;

  /// Whether the result list is being looked at, which alone lets a rest of
  /// the camera ask a round again.
  bool get isOpen => _open;

  /// Whether a round is confined to the visible area.
  bool get isConfined => _confined;

  /// The camera a round reads, its centre and its zoom, or `null` while there
  /// is none to read.
  MapViewport? get camera => _viewport;

  /// What the engine asks its rounds with.
  SearchConfiguration get configuration => _asking;

  /// States what the reader typed, [query].
  ///
  /// A round is asked once it has gone unchanged for the typing pause, and
  /// white space typed around the query already settled asks nothing.
  void setQuery(String query) {
    if (_closed || _typed == query) return;
    _typed = query;
    _pauseTimer?.cancel();
    _pauseTimer = null;
    if (_pause <= Duration.zero) {
      _settle(query);
    } else {
      _pauseTimer = Timer(_pause, () {
        _pauseTimer = null;
        _settle(query);
      });
    }
    _tell();
  }

  /// States whether the result list is being looked at, [isOpen], which alone
  /// lets a rest of the camera ask a round again.
  ///
  /// It changes nothing shown, and closing the list leaves a round in flight
  /// to land, so a reader who opens it again waits for nothing already asked.
  void setOpen(bool isOpen) {
    if (_closed || _open == isOpen) return;
    _open = isOpen;
    _syncRefresh();
  }

  /// States whether a round is confined to the visible area, [isConfined].
  ///
  /// A change is the reader asking another question, so it asks a fresh round,
  /// every section loading again.
  void setConfined(bool isConfined) {
    if (_closed || _confined == isConfined) return;
    _confined = isConfined;
    _syncRefresh();
    _schedule();
  }

  /// States the camera a round reads, [camera], its centre and its zoom, as it
  /// comes to rest, or `null` where there is none to read.
  ///
  /// While the list is open, the round confined and a query held, each rest
  /// asks the round again once the camera has rested for the refresh pause, a
  /// rest during the pause starting it again.
  void setCamera(MapViewport? camera) {
    if (_closed) return;
    _viewport = camera;
    if (!_isRefreshLive) return;
    _refreshTimer?.cancel();
    _refreshTimer = Timer(_refreshPause, () {
      _refreshTimer = null;
      _refreshes += 1;
      _schedule();
    });
  }

  /// Replaces what the engine asks its rounds with by [configuration].
  ///
  /// A change of the language, the cap, the branches, whether there is a
  /// fetch, or the language or the length system of the wording's units asks a
  /// fresh round; a configuration that changes none of them asks nothing, a
  /// replaced fetch, word resolver or handler included, so a widget may
  /// configure the engine each time it is built.
  void configure(SearchConfiguration configuration) {
    if (_closed) return;
    final before = _roundKey;
    _asking = configuration;
    _syncRefresh();
    if (_roundKey != before) {
      _schedule();
    } else {
      _tell();
    }
  }

  /// Asks the query again from the top, a fresh round, which is what a failed
  /// section's retry asks.
  void retry() {
    if (_closed) return;
    _retries += 1;
    _schedule();
  }

  /// Stops the engine for good: its pauses are cancelled, its requests out
  /// aborted, nothing lands after it, and every later command does nothing.
  ///
  /// The state stays as it was, and [subscribe]'s stream is closed.
  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _pauseTimer?.cancel();
    _pauseTimer = null;
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _abandonRound();
    unawaited(_states.close());
  }

  /// The branches a round asks, in the order their sections render.
  List<data_schema.SearchTarget> get _branches => _listed(_asking.targets);

  /// The identity of the round the engine would ask now.
  _RoundKey get _roundKey => _RoundKey(
    query: trimWhiteSpace(_settled),
    isConfined: _confined,
    language: _asking.language,
    limit: _asking.limit,
    branches: _branches,
    isLive: _asking.fetch != null,
    retries: _retries,
    unitsLanguage: _asking.wording.units?.language,
    unitsLength: _asking.wording.units?.length,
  );

  /// Whether a rest of the camera asks a round again: the engine open, its
  /// rounds confined, a query settled and a fetch to ask through.
  bool get _isRefreshLive =>
      !_closed &&
      _asking.fetch != null &&
      _open &&
      _confined &&
      trimWhiteSpace(_settled).isNotEmpty;

  /// Takes [typed] as the query the pause settled, and asks a round for it, or
  /// clears the search, as [searchQueryChangeOf] says; a query that trims to
  /// the one settled before asks nothing.
  void _settle(String typed) {
    final change = searchQueryChangeOf(trimWhiteSpace(_settled), typed);
    _settled = typed;
    if (change is SearchQueryUnchanged) return;
    _syncRefresh();
    _schedule();
  }

  /// Drops a pending rest of the camera where a rest no longer asks a round
  /// again.
  void _syncRefresh() {
    if (_isRefreshLive) return;
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  /// Starts a round for the query settled, abandoning the one in flight, or
  /// settles every section with nothing where there is nothing to ask: a blank
  /// query, or no fetch.
  void _schedule() {
    if (_closed) return;
    final query = trimWhiteSpace(_settled);
    final branches = _branches;
    final fetch = _asking.fetch;
    _abandonRound();
    if (fetch == null || query.isEmpty) {
      _lastKey = null;
      _isRefreshing = false;
      _commit(_cleared(branches, query));
      return;
    }
    final key = _roundKey;
    final isRefresh = key == _lastKey && _refreshes != _lastRefresh;
    _lastKey = key;
    _lastRefresh = _refreshes;
    _isRefreshing = isRefresh;
    if (isRefresh) {
      // A refresh keeps the rows in place under the query they answer, which
      // it shares.
      _commit(
        _with(
          _answered,
          isSearching: true,
          isSettled: false,
          hasFallenBack: false,
        ),
      );
    } else {
      _commit(
        SearchSnapshot(
          query: query,
          isSearching: true,
          sections: [
            for (final branch in branches)
              SearchSection(id: branch, state: SearchSectionState.loading),
          ],
        ),
      );
    }
    // The focus ranks a round around the camera's centre whether or not it is
    // confined; a camera whose centre names no point ranks around nothing and
    // confines nothing, and one whose zoom is no number confines nothing.
    final camera = _viewport;
    final focus = camera == null ? null : searchFocus(camera.center);
    final area =
        _confined && camera != null && focus != null && camera.zoom.isFinite
        ? searchViewportBounds(camera.center, camera.zoom)
        : null;
    final round = _Round(
      fetch: fetch,
      branches: branches,
      query: query,
      language: _asking.language,
      limit: _asking.limit,
      focus: focus,
      area: area,
      isRefresh: isRefresh,
    );
    _live = round;
    // A round abandoned before its microtask runs sends nothing.
    scheduleMicrotask(() => unawaited(_run(round)));
  }

  /// Abandons the round in flight, whose requests are aborted and whose
  /// answers land nowhere.
  void _abandonRound() {
    final round = _live;
    _live = null;
    round?.abort();
  }

  /// Whether [round] still writes: no later round took its place, and the
  /// engine is open.
  bool _isLive(_Round round) => !_closed && identical(_live, round);

  /// Asks [round]'s branches and settles the snapshot, asking once more
  /// everywhere where a confined round found nothing and none of its branches
  /// failed.
  Future<void> _run(_Round round) async {
    if (!_isLive(round)) return;
    final first = await _ask(round, round.area);
    if (!_isLive(round)) return;
    // Only a confined round that came back cleanly empty broadens, and never a
    // pan's: a reader panning is looking somewhere on purpose.
    final broadens =
        !round.isRefresh &&
        round.area != null &&
        first.isEveryEmpty &&
        !first.hadError;
    if (!broadens) {
      _isRefreshing = false;
      _commit(_with(_answered, isSearching: false, isSettled: true));
      return;
    }
    _commit(
      _with(
        _answered,
        isSearching: true,
        isSettled: false,
        hasFallenBack: true,
        sections: [
          for (final branch in round.branches)
            SearchSection(id: branch, state: SearchSectionState.loading),
        ],
      ),
    );
    await _ask(round, null);
    if (!_isLive(round)) return;
    _isRefreshing = false;
    _commit(_with(_answered, isSearching: false, isSettled: true));
  }

  /// Sends one request per branch of [round], confined to [area] where there
  /// is one, in the branches' order, and writes each section as its answer
  /// lands while the round is live.
  ///
  /// It answers once every branch has answered or failed: whether every
  /// section then stands settled with nothing, and whether a branch failed.
  Future<({bool isEveryEmpty, bool hadError})> _ask(
    _Round round,
    List<double>? area,
  ) async {
    final answers = <Future<bool>>[];
    for (final branch in round.branches) {
      final targets = enabledTargets(branch);
      if (targets == null) continue;
      final input = data_schema.SearchInput(
        query: round.query,
        language: round.language,
        limit: round.limit?.value,
        focus: round.focus,
        bbox: area,
        targets: targets,
      );
      answers.add(_answer(branch, input, round));
    }
    final failed = await Future.wait(answers);
    return (
      isEveryEmpty: _answered.sections.every(
        (section) => section.state.isSettled && section.rows.isEmpty,
      ),
      hadError: failed.contains(true),
    );
  }

  /// Sends [input], the request of [round] for [branch], and writes the
  /// section its answer or its failure fills while the round is live.
  ///
  /// It answers whether the request failed, or landed for a round no longer
  /// live, and never fails itself.
  Future<bool> _answer(
    data_schema.SearchTarget branch,
    data_schema.SearchInput input,
    _Round round,
  ) async {
    // A request of a round abandoned before it was sent is never sent.
    if (!_isLive(round)) return true;
    final signal = AbortSignal();
    round.signals.add(signal);
    data_schema.SearchResult result;
    try {
      result = await round.fetch(input, signal);
    } on Object catch (failure) {
      // A request the round's abandon withdrew lands for nobody; any other
      // failure is the branch's, and the section reads it before the host
      // hears of it.
      if (!_isLive(round)) return true;
      _replace(
        SearchSection(id: branch, state: SearchSectionState.failed(failure)),
        round,
      );
      _asking.onError?.call(failure);
      return true;
    } finally {
      round.signals.remove(signal);
    }
    if (!_isLive(round)) return true;
    _replace(
      searchSectionOf(result, branch, round.folded, _asking.wording),
      round,
    );
    return false;
  }

  /// Writes [section] into the snapshot in place of its branch's, while
  /// [round] is live; a refresh stays busy for the length of the round, since
  /// none of its sections loads.
  void _replace(SearchSection section, _Round round) {
    if (!_isLive(round)) return;
    final sections = [
      for (final held in _answered.sections)
        held.id == section.id ? section : held,
    ];
    _commit(
      _with(
        _answered,
        isSearching:
            _isRefreshing || sections.any((held) => held.state.isLoading),
        sections: sections,
      ),
    );
  }

  /// Holds [next] as the engine's answer and tells [subscribe]'s stream what a list shows.
  void _commit(SearchSnapshot next) {
    _answered = next;
    _tell();
  }

  /// Tells [subscribe]'s stream what a list shows, where it differs from what it was last
  /// told.
  void _tell() {
    final next = _shown();
    if (next == _state) return;
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }

  /// What a list shows for the query in the box.
  SearchSnapshot _shown() => shownSearchSnapshot(
    _answered,
    _typed,
    unansweredSearchSnapshot(
      _typed,
      isLive: _asking.fetch != null,
      targets: _branches,
    ),
  );
}

/// [targets] a round asks, each once, in the order first listed, a branch this
/// build cannot enable left out.
List<data_schema.SearchTarget> _listed(List<data_schema.SearchTarget> targets) {
  final listed = <data_schema.SearchTarget>[];
  for (final target in targets) {
    if (enabledTargets(target) == null || listed.contains(target)) continue;
    listed.add(target);
  }
  return listed;
}

/// The snapshot of a query asked nothing: every section of [branches] settled
/// with nothing, and no round settled.
SearchSnapshot _cleared(
  List<data_schema.SearchTarget> branches,
  String query,
) => SearchSnapshot(
  query: query,
  sections: [
    for (final branch in branches)
      SearchSection(id: branch, state: SearchSectionState.settled),
  ],
);

/// [snapshot] with the members given changed, every other kept.
SearchSnapshot _with(
  SearchSnapshot snapshot, {
  bool? isSearching,
  bool? isSettled,
  bool? hasFallenBack,
  List<SearchSection>? sections,
}) => SearchSnapshot(
  query: snapshot.query,
  isSearching: isSearching ?? snapshot.isSearching,
  isSettled: isSettled ?? snapshot.isSettled,
  hasFallenBack: hasFallenBack ?? snapshot.hasFallenBack,
  sections: sections ?? snapshot.sections,
);

/// What a round asks besides the rest that moves it on: a change of any member
/// means a fresh round rather than a refresh.
final class _RoundKey {
  _RoundKey({
    required this.query,
    required this.isConfined,
    required this.language,
    required this.limit,
    required this.branches,
    required this.isLive,
    required this.retries,
    required this.unitsLanguage,
    required this.unitsLength,
  });

  final String query;
  final bool isConfined;
  final data_schema.Language? language;
  final SearchLimit? limit;
  final List<data_schema.SearchTarget> branches;
  final bool isLive;
  final int retries;
  final String? unitsLanguage;
  final String? unitsLength;

  @override
  bool operator ==(Object other) =>
      other is _RoundKey &&
      other.query == query &&
      other.isConfined == isConfined &&
      other.language == language &&
      other.limit == limit &&
      geoEquals(other.branches, branches) &&
      other.isLive == isLive &&
      other.retries == retries &&
      other.unitsLanguage == unitsLanguage &&
      other.unitsLength == unitsLength;

  @override
  int get hashCode => Object.hash(query, retries);
}

/// One round from the moment it takes the slot: what it asks, where, and
/// through what, and the signals of its requests still out.
final class _Round {
  _Round({
    required this.fetch,
    required this.branches,
    required this.query,
    required this.language,
    required this.limit,
    required this.focus,
    required this.area,
    required this.isRefresh,
  });

  final SearchFetch fetch;
  final List<data_schema.SearchTarget> branches;
  final String query;

  /// [query] folded for matching, once for the round, which every row of
  /// every branch is matched against.
  late final String folded = foldedQuery(query);

  final data_schema.Language? language;
  final SearchLimit? limit;
  final List<double>? focus;
  final List<double>? area;
  final bool isRefresh;

  /// The signal of each request of the round still out.
  final Set<AbortSignal> signals = {};

  /// Aborts every request of the round still out.
  void abort() {
    for (final signal in signals.toList()) {
      signal.abort();
    }
  }
}
