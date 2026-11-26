/// Trail's one screen: a map with a search box over it, and a sheet with the itinerary's elevation
/// profile, its tables and its navigation.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter/widgets.dart';
import 'package:mountaya_client/mountaya_client.dart';
import 'package:mountaya_elements_flutter/mountaya_elements_flutter.dart';
import 'package:mountaya_geo/mountaya_geo.dart';
import 'package:mountaya_navigation_flutter/mountaya_navigation_flutter.dart';

import 'navigation_panel.dart';
import 'session_mint.dart';
import 'trail_itineraries.dart';
import 'trail_notice.dart';
import 'trail_platform.dart';
import 'trail_progress.dart';
import 'trail_run.dart';
import 'trail_settings.dart';
import 'words.dart';

/// Trail's screen, every step of the contract's `sdk/trail.yaml` over [settings].
///
/// Its State makes the client, the map, the itinerary cache, the voice and the device's location
/// source, and a navigation engine at each Start, and closes each in `dispose`: Dart has no
/// deinitializer, and none of the SDK's views closes an engine it was handed.
class TrailScreen extends StatefulWidget {
  /// The screen over [settings], read once as the app started.
  const TrailScreen({super.key, required this.settings});

  /// What the app read from its environment, or what a test hands in.
  final TrailSettings settings;

  @override
  State<TrailScreen> createState() => _TrailScreenState();
}

class _TrailScreenState extends State<TrailScreen> {
  /// The device's language, read once as the app started, which the client, the units and the
  /// voice each speak.
  late final String _language = widget.settings.language;

  /// The units the preferences panel picked, `null` until it picks any.
  UnitPreferences? _pickedUnits;

  /// The units the device's language writes in, until the preferences panel picks others.
  late final UnitPreferences _languageUnits = UnitPreferences(
    language: _language,
  );

  /// The units every figure on screen is written in.
  UnitPreferences get _units => _pickedUnits ?? _languageUnits;

  /// The device's time zone as the screen last read it, which every time on screen is written in,
  /// or `null` until the elements package's `deviceTimeZone` first answers and wherever the device
  /// names none, so no frame writes a cut-off or an arrival in a zone that is not the device's.
  String? _timeZone;

  // trail: trail.client
  late final SessionTokenEngine? _sessions =
      switch (widget.settings.sessionUrl) {
        final address? => SessionTokenEngine(mint: () => mintSession(address)),
        null => null,
      };
  late final Mountaya? _client = switch (widget.settings.publishableKey) {
    final key? => Mountaya(
      credential: Credential.publishable(
        key: key,
        sessionToken: switch (_sessions) {
          final sessions? => SessionToken.source(sessions),
          null => null,
        },
      ),
      language: _language,
    ),
    null => null,
  };

  // trail: trail.map
  late final MapEngine? _map = switch (_client) {
    final client? => MapEngine(client, geolocation: DeviceGeolocation()),
    null => null,
  };
  late final EngineListenable<MapState>? _mapState = switch (_map) {
    final map? => EngineListenable<MapState>(map),
    null => null,
  };

  /// Whether MapLibre has drawn its first style, so a fit has a canvas to frame on.
  bool _mapReady = false;

  // trail: trail.itinerary
  late final TrailItineraries _answers = TrailItineraries(_client);
  late final ItineraryResourceCache _itineraries = ItineraryResourceCache(
    _answers.read,
  );
  late final ItineraryResourceEngine _shown = ItineraryResourceEngine(
    _itineraries,
  );
  StreamSubscription<ItineraryResource>? _shownChanges;
  String? _shownId;
  String? _drawnId;
  String? _framedId;

  // trail: trail.location
  late final DeviceLocationSource _device = DeviceLocationSource(
    rate: LocationRate.walking,
  );
  bool _replaying = false;
  bool _starting = false;

  // trail: trail.voice
  late final SpeechNavigationVoice _voice = SpeechNavigationVoice(
    words: sentence,
    language: _language,
    fallbackLanguage: 'en',
  );

  /// The navigation running, from Start to Stop, or `null` while none runs.
  TrailRun? _run;

  /// Whether the sheet is dragged open, which adds the itinerary's tables.
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_showMap());
    unawaited(_voice.prepare());
    unawaited(_readTimeZone());
    _shownChanges = _shown.subscribe().listen(_itineraryChanged);
    unawaited(_showItinerary());
  }

  @override
  void dispose() {
    unawaited(_shownChanges?.cancel());
    _run?.stop();
    _device.close();
    unawaited(_voice.close());
    unawaited(TrailPlatform.keepAwake(awake: false));
    _shown.close();
    _mapState?.dispose();
    _map?.close();
    unawaited(_client?.close());
    super.dispose();
  }

  // trail: trail.map
  /// Shows the Tile API's first terrain.
  ///
  /// Nobody awaits it, so it catches every failure the terrain completes with: the map tells a
  /// catalogue read that failed as an event of its own, and holds a refusal of the key in its
  /// state, `MapState.isAccessRequired`, which the notice reads, and a catalogue with no terrain
  /// leaves the base map as it was, which is all Trail would do of either.
  Future<void> _showMap() async {
    final map = _map;
    if (map == null) return;
    try {
      await map.setTerrain();
    } on MountayaException {
      // A catalogue that could not be read, refused, offline or failing, is told as a
      // `MapEventAccessRefused` or a `MapEventFailure`.
    } on MapException {
      // A catalogue that lists no terrain leaves the base map as it was.
    }
  }

  /// Reads the device's time zone through the elements package as the screen opens, which throws
  /// nothing: none where the device names none, so Trail writes no time rather than one in a zone
  /// that is not the device's.
  Future<void> _readTimeZone() async {
    final zone = await deviceTimeZone();
    if (!mounted || zone == _timeZone) return;
    setState(() => _timeZone = zone);
  }

  // trail: trail.itinerary
  /// Settles the itinerary shown: the one `MOUNTAYA_ITINERARY_ID` names where the key reads it,
  /// the demo otherwise.
  Future<void> _showItinerary() async {
    final demo = await _answers.demo;
    if (!mounted) return;
    final id = _client == null
        ? demo.id
        : widget.settings.itineraryId ?? demo.id;
    setState(() => _shownId = id);
    _shown.configure(_itineraries, id);
    _itineraryChanged(_shown.state);
  }

  void _itineraryChanged(ItineraryResource resource) {
    if (resource is ItineraryResourceResolved) _drawItinerary();
  }

  /// Draws the itinerary the cache holds on the map, as `itineraryDrawing` lays it out, and frames
  /// it, once.
  void _drawItinerary() {
    final map = _map;
    final id = _shownId;
    final itinerary = id == null ? null : _answers.held(id);
    if (map == null || itinerary == null || _drawnId == id) return;
    _drawnId = id;
    final drawing = itineraryDrawing(itinerary);
    map
      ..addSource(drawing.source)
      ..addLayer(drawing.layer);
    for (final marker in drawing.markers) {
      map.addMarker(marker);
    }
    _frameItinerary();
  }

  /// Frames the itinerary drawn, once, as soon as the map has a canvas to frame it on.
  void _frameItinerary() {
    final map = _map;
    final id = _drawnId;
    final itinerary = id == null ? null : _answers.held(id);
    if (map == null || itinerary == null || !_mapReady || _framedId == id) {
      return;
    }
    _framedId = id;
    if (itineraryBounds(itinerary.segments) case final bounds?) {
      map.fitBounds(bounds, _framing);
    }
  }

  // trail: trail.location
  /// Starts following the itinerary shown with an engine of its own: on a replay of the route while
  /// Replay is on, and otherwise on the device's positions, asking for when-in-use location access
  /// first.
  ///
  /// Nobody awaits it, so it catches the one failure it meets: a location channel that cannot say
  /// where the app stands leaves the navigation unstarted, as [TrailPlatform] leaves its own
  /// channel's failure.
  Future<void> _start() async {
    final id = _shownId;
    if (id == null || _starting || _run != null) return;
    _starting = true;
    try {
      final LocationSource location;
      if (_replaying) {
        location = ReplayLocationSource(
          metersPerSecond: widget.settings.replayMetersPerSecond,
        );
      } else {
        await TrailPlatform.requestLocationAccess();
        try {
          await _device.recheckPermission();
        } on PlatformException {
          return;
        }
        location = _device;
      }
      if (!mounted) return;
      // trail: trail.navigation
      final run = TrailRun(
        engine: DeviceNavigationEngine<String>(
          route: _answers.route,
          location: location,
          voice: _voice,
        ),
        map: _map,
      );
      setState(() => _run = run);
      unawaited(TrailPlatform.keepAwake(awake: true));
      run.engine.start(id);
    } finally {
      _starting = false;
    }
  }

  // trail: trail.stop
  /// Ends the navigation wherever it stands: the engine, its positions and its voice stop, the
  /// engine is let go, and Start shows again.
  void _stop() {
    _run?.stop();
    setState(() => _run = null);
    unawaited(TrailPlatform.keepAwake(awake: false));
  }

  /// Writes a cut-off's words in the device's language and time zone, handed to the elements that
  /// write one, or `null` where none can be written (`cutoffWriterOf`), so they write none.
  String Function(DateTime cutoff)? get _cutoff =>
      cutoffWriterOf(language: _language, timeZone: _timeZone);

  @override
  Widget build(BuildContext context) {
    final map = _map;
    return Stack(
      children: [
        Positioned.fill(
          child: map == null
              ? const ColoredBox(color: Color(0xffe9ecef))
              : MapView(
                  engine: map,
                  onReady: (_) {
                    _mapReady = true;
                    _frameItinerary();
                  },
                ),
        ),
        SafeArea(
          child: Padding(
            // The map is drawn full bleed and marks the top-left corner of its safe area with
            // Mountaya's watermark, so the search box starts below the mark's frame.
            padding: EdgeInsets.fromLTRB(12, watermarkClearance + 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (map == null)
                  // trail: trail.no-key
                  const TrailNotice(
                    identifier: 'trail.notice',
                    text: Words.notice,
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 64),
                    // trail: trail.search
                    child: SearchControl(
                      map: map,
                      units: _units,
                      enabled: widget.settings.sessionUrl != null,
                      strings: widget.settings.sessionUrl == null
                          ? const {
                              'search.placeholder': Words.searchNeedsSession,
                            }
                          : null,
                    ),
                  ),
                  _RefusalNotice(mapState: _mapState),
                ],
              ],
            ),
          ),
        ),
        if (map != null)
          SafeArea(
            child: MapControls(
              map: map,
              zoom: true,
              compass: true,
              geolocate: true,
              layers: true,
              offersTime: true,
              pois: true,
              preferences: true,
              unitPreferences: _units,
              onUnitPreferencesChanged: (units) =>
                  setState(() => _pickedUnits = units),
            ),
          ),
        _Sheet(
          run: _run,
          panel: _panel,
          isExpanded: _expanded,
          onExpanded: (expanded) => setState(() => _expanded = expanded),
          itineraries: _itineraries,
          shownId: _shownId,
          map: _map,
          units: _units,
          formatCutoffAt: _cutoff,
        ),
      ],
    );
  }

  /// The top of the sheet, for the navigation standing at [state]: running from Start until Stop,
  /// whatever its engine's status.
  Widget _panel(NavigationState state) => NavigationPanel(
    isRunning: _run != null,
    hasArrived: state.status == NavigationStatus.arrived,
    instruction: instructionOf(state),
    progress: progressOf(
      state,
      units: _units,
      language: _language,
      timeZone: _timeZone,
      now: clock.now(),
    ),
    replaying: _replaying,
    canStart: _shownId != null,
    onReplayToggled: (on) => setState(() => _replaying = on),
    onStart: () => unawaited(_start()),
    onStop: _stop,
  );
}

// trail: trail.no-key
/// The map's own notice, while the API refuses the key what the map asks for, which the map holds
/// as `MapState.isAccessRequired` until a source it refused loads again.
class _RefusalNotice extends StatelessWidget {
  const _RefusalNotice({required this.mapState});

  /// The map's state, or `null` where no map is drawn.
  final EngineListenable<MapState>? mapState;

  @override
  Widget build(BuildContext context) {
    final state = mapState;
    if (state == null) return const SizedBox.shrink();
    return ValueListenableBuilder<MapState>(
      valueListenable: state,
      builder: (context, map, _) => map.isAccessRequired
          ? const Padding(
              padding: EdgeInsets.only(top: 8, right: 64),
              child: TrailNotice(text: Words.mapRefused),
            )
          : const SizedBox.shrink(),
    );
  }
}

/// The share of the screen the sheet rises to at most, on a screen [height] tall whose safe area
/// starts [safeTop] below its top: its top never above the safe area's top plus
/// `watermarkClearance`, so the sheet, Trail's own view over the map, never rises into the
/// watermark's frame, as the SDK's own views never do.
double _sheetMaxShare({required double height, required double safeTop}) {
  if (height <= 0) return 1;
  final share = (height - safeTop - watermarkClearance) / height;
  return math.min(1.0, math.max(0.0, share));
}

/// The sheet: the navigation, the elevation profile, and, dragged open, the tables.
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.run,
    required this.panel,
    required this.isExpanded,
    required this.onExpanded,
    required this.itineraries,
    required this.shownId,
    required this.map,
    required this.units,
    required this.formatCutoffAt,
  });

  /// The navigation running, or `null` while none runs.
  final TrailRun? run;

  /// Called to build the top of the sheet for the navigation standing at a state.
  final Widget Function(NavigationState state) panel;

  /// Whether the sheet is dragged open far enough to show the tables.
  final bool isExpanded;

  /// Called with whether the sheet is dragged open far enough, each time that changes.
  final ValueChanged<bool> onExpanded;

  /// The cache every element reads the itinerary from.
  final ItineraryResourceCache itineraries;

  /// The id of the itinerary shown, or `null` before one is.
  final String? shownId;

  /// The map the elements write to, or `null` where none is drawn.
  final MapEngine? map;

  /// The units every figure is written in.
  final UnitPreferences units;

  /// Writes a cut-off's moment in the device's time zone, or `null` before that zone is read,
  /// which leaves every cut-off unwritten.
  final String Function(DateTime cutoff)? formatCutoffAt;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // The sheet's top is capped at the safe area's top plus the watermark's clearance, so it
      // never rises into the mark's frame however far it is dragged.
      final most = _sheetMaxShare(
        height: constraints.maxHeight,
        safeTop: MediaQuery.viewPaddingOf(context).top,
      );
      return NotificationListener<DraggableScrollableNotification>(
        onNotification: (notification) {
          final expanded = notification.extent > 0.6;
          if (expanded != isExpanded) onExpanded(expanded);
          return false;
        },
        child: DraggableScrollableSheet(
          initialChildSize: math.min(0.45, most),
          minChildSize: math.min(0.3, most),
          maxChildSize: most,
          builder: (context, scroll) => DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xffffffff),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 12)],
            ),
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const _Handle(),
                switch (run) {
                  null => panel(NavigationState.idle),
                  final run => ValueListenableBuilder<NavigationState>(
                    valueListenable: run.state,
                    builder: (context, state, _) => panel(state),
                  ),
                },
                const SizedBox(height: 16),
                // trail: trail.profile
                Semantics(
                  identifier: 'trail.profile',
                  container: true,
                  child: SizedBox(
                    height: 220,
                    child: ItineraryProfile(
                      cache: itineraries,
                      itineraryId: shownId,
                      map: map,
                      units: units,
                      parts: const {
                        ProfilePart.amenities,
                        ProfilePart.tooltip,
                        ProfilePart.distanceAxis,
                        ProfilePart.navigator,
                      },
                      formatCutoffAt: formatCutoffAt,
                    ),
                  ),
                ),
                if (isExpanded) ...[
                  const SizedBox(height: 24),
                  ItinerarySegmentTable(
                    cache: itineraries,
                    itineraryId: shownId,
                    map: map,
                    units: units,
                  ),
                  const SizedBox(height: 24),
                  ItineraryWaypointTable(
                    cache: itineraries,
                    itineraryId: shownId,
                    map: map,
                    units: units,
                    formatCutoffAt: formatCutoffAt,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// How the camera frames the itinerary: clear of the watermark and the search box above, and the
/// sheet below.
const CameraFit _framing = CameraFit(
  padding: PixelPadding(top: 190, right: 48, bottom: 360, left: 48),
);

/// The handle a reader drags the sheet open by, onto the itinerary's tables.
class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Semantics(
    label: Words.details,
    container: true,
    child: const Center(
      child: Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xffced4da),
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
          child: SizedBox(width: 40, height: 4),
        ),
      ),
    ),
  );
}
