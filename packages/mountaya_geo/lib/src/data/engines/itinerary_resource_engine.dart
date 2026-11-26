import 'dart:async';

import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../state/contracts/engine.dart';
import '../contracts/itinerary_resource.dart';
import '../contracts/itinerary_resource_idle.dart';
import '../contracts/itinerary_resource_resolved.dart';
import '../contracts/itinerary_resource_resolving.dart';
import 'itinerary_resource_cache.dart';

/// The engine that resolves an itinerary by its id into what an element draws: the
/// geometry its profile walks, the figures the server stated, its legs and its
/// waypoints, shown all at once (`geo.data.itinerary-resource`).
///
/// Its answers are its cache's, shared with every engine handed that cache, so a
/// profile and a table over one itinerary make one read between them
/// ([ItineraryResourceCache]).
///
/// - **Idle with no id.** An empty id is none, since it is the id a binding
///   holds while it holds no itinerary.
/// - **Resolving, showing nothing, until its answer lands**, then every
///   projection at once; a failure shows nothing but what its source failed
///   with.
/// - **A new question shows nothing of the one before it.** Another id,
///   surface or cache shows nothing of the itinerary before, since another
///   drawn under it would read as this one, and an answer to a question it no
///   longer asks never lands, a failure of one included.
/// - **An answer held is shown at once**, before the call that asked returns,
///   and a question asked again asks nothing.
/// - **An invalidation of what it watches asks again**, showing what it
///   showed until the new answer lands.
///
/// ```dart
/// final profile = ItineraryResourceEngine(itineraries, itineraryId: 'itin');
/// final shown = profile.state;
/// profile.subscribe().listen((resource) => redraw(resource));
/// ```
///
/// It asks as soon as it is handed a question, by its constructor as by
/// [configure], and keeps no time. It never cancels a read, since an answer
/// is shared. [subscribe]'s stream is told a state only where it differs from the one
/// before it. Its cache keeps it watching until it is closed, holding it
/// weakly, so an engine let go of without a close is not kept alive by the
/// cache: whoever constructed it closes it, and a closed engine is inert. It
/// closes no cache it was handed.
final class ItineraryResourceEngine implements Engine<ItineraryResource> {
  /// An engine reading through [cache], asking at once about the itinerary
  /// [itineraryId] names on [surface], or idle with none.
  ItineraryResourceEngine(
    ItineraryResourceCache cache, {
    String? itineraryId,
    rest_schema.ReadSurface? surface,
  }) : _cache = cache,
       _itineraryId = itineraryId,
       _surface = surface {
    cache.watch(this, _revalidateWatched);
    _ask(keepingShown: false);
  }

  final StreamController<ItineraryResource> _states =
      StreamController<ItineraryResource>.broadcast();

  ItineraryResource _state = const ItineraryResourceIdle();

  /// The cache the itinerary is read through, which the engine watches.
  ItineraryResourceCache _cache;

  /// The id asked about, as the engine was handed it.
  String? _itineraryId;

  /// The surface asked about, `null` for the one the credential reads by
  /// default.
  rest_schema.ReadSurface? _surface;

  /// The ticket of the read whose answer the state waits for, `null` where it
  /// waits for none.
  int? _waiting;

  int _nextTicket = 0;

  bool _closed = false;

  /// What the element shows, `ItineraryResourceIdle` until it is handed an
  /// id.
  @override
  ItineraryResource get state => _state;

  /// Every change of [state], in order, as a broadcast stream: a listener is
  /// told the changes after it subscribes, never the state it subscribed on,
  /// so a reader takes [state] first.
  @override
  Stream<ItineraryResource> subscribe() => _states.stream;

  /// Hands the engine a question: the itinerary [itineraryId] names on
  /// [surface], read through [cache].
  ///
  /// It asks where the question differs from the one held, by its cache, its
  /// id or its surface, an empty id being none, and does nothing where it is
  /// the same. [surface] is `null` for the surface the credential reads by
  /// default, the draft for a member of its organization, and
  /// `ReadSurface.published` for the published snapshot.
  void configure(
    ItineraryResourceCache cache,
    String? itineraryId, {
    rest_schema.ReadSurface? surface,
  }) {
    if (_closed) return;
    final unchanged =
        identical(cache, _cache) &&
        _asked(_itineraryId) == _asked(itineraryId) &&
        _surface == surface;
    if (unchanged) return;
    if (!identical(cache, _cache)) {
      _cache.unwatch(this);
      cache.watch(this, _revalidateWatched);
      _cache = cache;
    }
    _itineraryId = itineraryId;
    _surface = surface;
    _ask(keepingShown: false);
  }

  /// Stops the engine for good: no answer lands after it, its cache asks
  /// nothing more for it, and every later command does nothing.
  ///
  /// The state stays as it was, and [subscribe]'s stream is closed.
  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _waiting = null;
    _cache.unwatch(this);
    unawaited(_states.close());
  }

  /// Acts on how the read asked under [ticket] ended, where the state still
  /// waits for it: an answer is shown, and a failure shows nothing.
  void _landed(int ticket, ItineraryResource outcome) {
    if (_closed || ticket != _waiting) return;
    _waiting = null;
    _commit(outcome);
  }

  /// Has [engine] ask again, as its cache calls it where an invalidation
  /// dropped what it watches: a function of the engine handed in, rather than
  /// a closure over it, so the cache holding it keeps no engine alive.
  static void _revalidateWatched(
    ItineraryResourceEngine engine,
    String? dropped,
  ) => engine._revalidate(dropped);

  /// Asks again where an invalidation of the itinerary [dropped] names, or of
  /// every itinerary where it is `null`, dropped what the engine asks about,
  /// showing what it shows until the new answer lands.
  void _revalidate(String? dropped) {
    if (_closed) return;
    final asked = _asked(_itineraryId);
    if (asked == null || (dropped != null && dropped != asked)) return;
    _ask(keepingShown: true);
  }

  /// Asks the cache the question held: idle where it names no id, shown at
  /// once where the cache holds its answer, and otherwise waited for, showing
  /// nothing, or, where [keepingShown], what it shows.
  void _ask({required bool keepingShown}) {
    final id = _asked(_itineraryId);
    if (id == null) {
      _waiting = null;
      _commit(const ItineraryResourceIdle());
      return;
    }
    final ticket = _nextTicket++;
    // Waited for before the cache is asked, so an answer landing within the
    // asking is never lost.
    _waiting = ticket;
    final resolved = _cache.read(
      id,
      _surface,
      (outcome) => _landed(ticket, outcome),
    );
    if (resolved != null) {
      _waiting = null;
      _commit(ItineraryResourceResolved(resolved));
      return;
    }
    if (_waiting == ticket && !keepingShown) {
      _commit(const ItineraryResourceResolving());
    }
  }

  /// Shows [next], telling [subscribe]'s stream where it differs from what is shown.
  void _commit(ItineraryResource next) {
    if (next == _state) return;
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }

  /// The id a question asks about: none for no id and for an empty one.
  static String? _asked(String? itineraryId) =>
      itineraryId == null || itineraryId.isEmpty ? null : itineraryId;
}
