import 'dart:async';

import '../../state/contracts/engine.dart';
import '../contracts/layers.dart';
import '../contracts/layers_selection.dart';
import '../contracts/layers_selection_target.dart';

/// The terrain, classic overlay, enrichments and pinned instant behind a
/// layers picker (`geo.layers.selection`, `geo.layers.selection-outcome`,
/// `geo.layers.selection-instant`): it reads the layers catalogue of the map
/// it drives, holds what the reader asked for, and drives the map by the
/// catalogue's rules.
///
/// - **One classic overlay.** A slope, a snow depth and an avalanche risk each
///   repaint the same ground, so selecting one replaces the last, and a second
///   press on the one selected clears it.
/// - **Enrichments stack.** A hillshade under a slope overlay is a
///   composition, so each toggles on and off by itself, kept in the order it
///   was turned on, one turned on again going last.
/// - **The terrain the map shows.** Once the catalogue lands, a selection with
///   no terrain selected states the one the map reports it shows, and none for
///   a map that reports none, so a picker marks what the map draws and never a
///   guess; a terrain selected first is kept, and nothing asks the map to
///   switch to the one it reports.
/// - **One pinned instant.** A pin is held as the reader asked for it, or
///   none, the clock's reading, and drives the map's time-aware overlays
///   ([setInstant]); it stands through every other command.
///
/// The selection is what was asked for and the map is what is drawn, neither
/// mirrored into the other: each command drives the map as it is made,
/// whether or not anyone reads the state, and a command the map refuses keeps
/// what it asked for and reports the refusal, `state.refusal`, until a later
/// command or catalogue read settles. A map handed in place of another, or
/// none, starts an empty selection, the same map brought back included, and
/// no catalogue or outcome owed to a map it drove before lands. With no map a
/// command is held and drives nothing.
///
/// ```dart
/// final layers = LayersSelectionEngine(map: map);
/// layers.setOverlay('slopes');
/// layers.toggleEnrichment('hillshade');
/// ```
///
/// It reads the catalogue as soon as it is handed a map, by its constructor as
/// by [configure]; a map shares one catalogue read among every reader
/// (`map.layers.manifest`), so an engine made and dropped costs no read. A
/// read that fails is kept by nobody, and [configure] handed the same map asks
/// again. It keeps no time: it only awaits the futures its map hands it.
///
/// A command is given to the map before the call that makes it returns, in
/// the order made. [subscribe]'s stream is told a state only where it differs from the one
/// before it. Closing the engine cancels nothing it sent, so a command made
/// still reaches the map, and lands nothing more; a closed engine is inert.
/// The engine is closed by whoever constructed it, and it closes no map it was
/// handed.
final class LayersSelectionEngine implements Engine<LayersSelection> {
  /// A selection driving [map], whose catalogue it reads at once, or none.
  LayersSelectionEngine({LayersSelectionTarget? map}) : _map = map {
    _readCatalogue();
  }

  final StreamController<LayersSelection> _states =
      StreamController<LayersSelection>.broadcast();

  LayersSelection _state = LayersSelection();

  /// The map the selection drives, or `null` for none.
  LayersSelectionTarget? _map;

  /// How many maps the engine was handed, which numbers the selection a
  /// command is made under, so an outcome owed to an earlier one lands
  /// nowhere, the same map brought back included.
  int _drives = 0;

  /// The number of the catalogue read the selection waits for, or `null` for
  /// none.
  int? _catalogueRead;

  int _nextRead = 0;

  bool _closed = false;

  /// What the selection holds now.
  @override
  LayersSelection get state => _state;

  /// Every change of [state], in order, as a broadcast stream: a listener is
  /// told the changes after it subscribes, never the state it subscribed on,
  /// so a reader takes [state] first.
  @override
  Stream<LayersSelection> subscribe() => _states.stream;

  /// Hands the selection the map it drives, or none.
  ///
  /// The map it drives already changes nothing, unless its catalogue read
  /// failed, which it asks again; another one, `null` included, starts an
  /// empty selection and reads its catalogue.
  void configure(LayersSelectionTarget? map) {
    if (_closed) return;
    if (identical(map, _map)) {
      if (_state.catalogue == null && _catalogueRead == null) {
        _readCatalogue();
      }
      return;
    }
    _map = map;
    _drives += 1;
    _catalogueRead = null;
    _commit(LayersSelection());
    _readCatalogue();
  }

  /// Selects the terrain [slug] names and switches the map's base map to it.
  ///
  /// The map is asked even for the terrain already selected, which is how a
  /// switch it refused is tried again.
  void setTerrain(String slug) {
    if (_closed) return;
    final held = _state;
    if (held.terrain != slug) {
      _commit(
        LayersSelection(
          catalogue: held.catalogue,
          terrain: slug,
          overlay: held.overlay,
          enrichments: held.enrichments,
          instant: held.instant,
          refusal: held.refusal,
        ),
      );
    }
    _drive((map) => map.setTerrain(slug));
  }

  /// Selects the classic overlay [slug] names in place of the one selected
  /// before, and draws it.
  ///
  /// The slug already selected clears it, which is what a second press means,
  /// and `null` clears whatever is selected.
  void setOverlay(String? slug) {
    if (_closed) return;
    final held = _state;
    final selected = held.overlay == slug ? null : slug;
    if (held.overlay != selected) {
      _commit(
        LayersSelection(
          catalogue: held.catalogue,
          terrain: held.terrain,
          overlay: selected,
          enrichments: held.enrichments,
          instant: held.instant,
          refusal: held.refusal,
        ),
      );
    }
    _drive(
      (map) => selected == null ? map.clearOverlay() : map.setOverlay(selected),
    );
  }

  /// Turns the enrichment [slug] names on where it is off, last among those
  /// on, and off where it is on, leaving every other overlay as it is.
  void toggleEnrichment(String slug) {
    if (_closed) return;
    final held = _state;
    final isOn = held.enrichments.contains(slug);
    _commit(
      LayersSelection(
        catalogue: held.catalogue,
        terrain: held.terrain,
        overlay: held.overlay,
        enrichments: isOn
            ? [
                for (final enrichment in held.enrichments)
                  if (enrichment != slug) enrichment,
              ]
            : [...held.enrichments, slug],
        instant: held.instant,
        refusal: held.refusal,
      ),
    );
    _drive(
      (map) => isOn ? map.removeEnrichment(slug) : map.addEnrichment(slug),
    );
  }

  /// Pins [instant], the moment the map's time-aware overlays show, or none
  /// where it is `null`, which is the clock's reading, and drives the map to
  /// it (`geo.layers.selection-instant`).
  ///
  /// A pin is a command as the others are: it is held as asked, the map is
  /// asked even for the instant already pinned, which is how a pin it
  /// refused is tried again, and its refusal is reported as any command's.
  /// The pin stands through every other command, and a map handed in place of
  /// this one starts with none pinned.
  void setInstant(DateTime? instant) {
    if (_closed) return;
    final held = _state;
    _commit(
      LayersSelection(
        catalogue: held.catalogue,
        terrain: held.terrain,
        overlay: held.overlay,
        enrichments: held.enrichments,
        instant: instant,
        refusal: held.refusal,
      ),
    );
    _drive((map) => map.setInstant(instant));
  }

  /// Stops the engine for good: no catalogue or outcome lands after it, and
  /// every later command does nothing.
  ///
  /// The state stays as it was, and [subscribe]'s stream is closed.
  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _map = null;
    _catalogueRead = null;
    unawaited(_states.close());
  }

  /// Reads the catalogue of the map the selection drives, where it holds none,
  /// and folds it in as it lands while the selection still waits for it.
  void _readCatalogue() {
    final map = _map;
    if (map == null || _closed || _state.catalogue != null) return;
    final read = _nextRead;
    _nextRead += 1;
    _catalogueRead = read;
    unawaited(_landCatalogue(map, read));
  }

  Future<void> _landCatalogue(LayersSelectionTarget map, int read) async {
    final Layers catalogue;
    try {
      catalogue = await map.loadLayers();
    } on Object catch (failure) {
      if (_closed || _catalogueRead != read) return;
      _catalogueRead = null;
      final held = _state;
      _commit(
        LayersSelection(
          catalogue: held.catalogue,
          terrain: held.terrain,
          overlay: held.overlay,
          enrichments: held.enrichments,
          instant: held.instant,
          refusal: failure,
        ),
      );
      return;
    }
    if (_closed || _catalogueRead != read) return;
    _catalogueRead = null;
    final held = _state;
    _commit(
      LayersSelection(
        catalogue: catalogue,
        // The map is asked what it shows only while nothing is selected, as
        // the catalogue lands.
        terrain: held.terrain ?? map.terrain,
        overlay: held.overlay,
        enrichments: held.enrichments,
        instant: held.instant,
      ),
    );
  }

  /// Runs [command] on the map the selection drives, at once, and reports its
  /// outcome while the selection it was made under stands: its refusal, or,
  /// where it succeeds, the end of a refusal an earlier one reported.
  void _drive(Future<void> Function(LayersSelectionTarget map) command) {
    final map = _map;
    if (map == null) return;
    unawaited(_settle(map, command, _drives));
  }

  Future<void> _settle(
    LayersSelectionTarget map,
    Future<void> Function(LayersSelectionTarget map) command,
    int drive,
  ) async {
    Object? refusal;
    try {
      // The command reaches the map before the first await, so it is given
      // the map before the call that made it returns, and a map that throws
      // instead of returning a future refuses it all the same.
      await command(map);
    } on Object catch (failure) {
      refusal = failure;
    }
    if (_closed || _drives != drive) return;
    final held = _state;
    if (refusal == null && held.refusal == null) return;
    _commit(
      LayersSelection(
        catalogue: held.catalogue,
        terrain: held.terrain,
        overlay: held.overlay,
        enrichments: held.enrichments,
        instant: held.instant,
        refusal: refusal,
      ),
    );
  }

  /// Holds [next] and tells [subscribe]'s stream, where it differs from the state held.
  void _commit(LayersSelection next) {
    if (next == _state) return;
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }
}
