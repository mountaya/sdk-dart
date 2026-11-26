import 'dart:async';

import 'package:meta/meta.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../contracts/itinerary_resource.dart';
import '../contracts/itinerary_resource_failed.dart';
import '../contracts/itinerary_resource_resolved.dart';
import '../contracts/itinerary_source.dart';
import '../contracts/resolved_itinerary.dart';

/// The answers about itineraries that the elements reading through one client
/// share: one read for every element asking about one itinerary on one
/// surface, whatever their number (`geo.data.itinerary-cache`).
///
/// An app makes one per client, over that client's [ItinerarySource], and
/// hands it to every `ItineraryResourceEngine` that reads through the client.
/// Answers are shared by cache, itinerary and surface, so two clients, whose
/// credentials may see two itineraries under one id, never share one. A Dart
/// function has no identity an app can be held to keying answers by, so the
/// cache an app makes is what holds its client's answers, and they go with
/// it.
///
/// ```dart
/// final itineraries = ItineraryResourceCache(source);
/// final profile = ItineraryResourceEngine(itineraries, itineraryId: 'itin');
/// // Once the app has saved the itinerary, every element over it reads it
/// // again.
/// itineraries.invalidate('itin');
/// ```
///
/// An element asking a question already asked joins its read, or is shown
/// its answer, and asks nothing. The [capacity] answers read most recently
/// are kept, a read in flight among them, the one read least recently dropped
/// past it, and a read dropped while in flight still lands for the elements
/// waiting on it. A failure is dropped at once, so the next question asks
/// again, and [invalidate] drops answers the app knows are stale and asks
/// again for every element watching one, each showing what it showed until
/// the new answer lands.
///
/// Each read is asked of the source as soon as an element asks, and lands on
/// the zone the asking ran in once the source's future completes. No read is
/// cancelled, since an answer is shared and an element that stopped waiting
/// for one would cancel it for every element still waiting. The cache holds
/// the engines that watch its answers weakly, as `sdk-swift`'s does, so an
/// engine its owner let go of without closing it is not kept alive and asked
/// again at every invalidation, while a closed engine stops watching at once.
/// The cache keeps no time and holds no lock: it and its engines are driven
/// from one isolate.
final class ItineraryResourceCache {
  /// A cache of the answers [source] reads.
  ItineraryResourceCache(this._source);

  /// How many answers a cache keeps: the itineraries it read most recently,
  /// each on one surface, a read in flight counted.
  static const int capacity = 16;

  final ItinerarySource _source;

  final Map<_Key, _Entry> _entries = {};

  /// Every key the cache holds, the one read least recently first.
  final List<_Key> _recency = [];

  /// Every read in flight, by its number, whether or not the cache still
  /// keeps it.
  final Map<int, _Flight> _flights = {};

  int _nextFlight = 0;

  /// Every engine watching an answer of the cache, held weakly, in the order
  /// each began to.
  final List<_Watcher<Object>> _watchers = [];

  /// Drops what the cache holds of the itinerary [itineraryId] names, on every
  /// surface, or every answer it holds where [itineraryId] is `null`, and asks
  /// again for every engine watching what it dropped, in the order each began
  /// to watch, each showing what it showed until the new answer lands.
  ///
  /// The engines over one itinerary on one surface make one read between them.
  ///
  /// An app calls it once it has changed an itinerary (a save, a publish), so
  /// every element over it shows the itinerary as it now stands. A read in
  /// flight it drops still lands for the engines waiting on it, and is not
  /// kept.
  void invalidate([String? itineraryId]) {
    if (itineraryId == null) {
      _entries.clear();
      _recency.clear();
    } else {
      _entries.removeWhere((key, _) => key.$1 == itineraryId);
      _recency.removeWhere((key) => key.$1 == itineraryId);
    }
    _watchers.removeWhere((watcher) => watcher.isGone);
    for (final watcher in _watchers.toList()) {
      watcher.revalidate(itineraryId);
    }
  }

  /// Answers a question from the cache: the answer where it holds one, which
  /// is then the answer read most recently, and `null` where the asker is to
  /// wait for a read it joins or one sent for it now, [landed] being told how
  /// that read ended.
  @internal
  ResolvedItinerary? read(
    String itineraryId,
    rest_schema.ReadSurface? surface,
    void Function(ItineraryResource outcome) landed,
  ) {
    final key = (itineraryId, surface?.value);
    switch (_entries[key]) {
      case _Answered(:final resolved):
        _touch(key);
        return resolved;
      case _Reading(:final number):
        _touch(key);
        _flights[number]?.waiting.add(landed);
        return null;
      case null:
        break;
    }
    final number = _nextFlight++;
    _flights[number] = _Flight(key, [landed]);
    _entries[key] = _Reading(number);
    _recency.add(key);
    while (_recency.length > capacity) {
      _entries.remove(_recency.removeAt(0));
    }
    unawaited(_ask(number, itineraryId, surface));
    return null;
  }

  /// Has the cache call [revalidate] with [watcher] when an invalidation drops
  /// what [watcher] watches, holding [watcher] weakly: one its owner let go of
  /// is dropped rather than kept and asked again for ever.
  ///
  /// [revalidate] is handed the watcher at each call, so it captures none and
  /// keeps none alive.
  ///
  /// Watching again does nothing more.
  @internal
  void watch<T extends Object>(
    T watcher,
    void Function(T watcher, String? dropped) revalidate,
  ) {
    _watchers.removeWhere((held) => held.isGone);
    if (_watchers.any((held) => held.holds(watcher))) return;
    _watchers.add(_Watcher<T>(watcher, revalidate));
  }

  /// Has the cache ask nothing more for [watcher].
  @internal
  void unwatch(Object watcher) {
    _watchers.removeWhere((held) => held.isGone || held.holds(watcher));
  }

  /// Asks the source for the read [number], and lands how it ended.
  Future<void> _ask(
    int number,
    String itineraryId,
    rest_schema.ReadSurface? surface,
  ) async {
    ItineraryResource outcome;
    try {
      final answer = await _source(itineraryId, surface);
      outcome = ItineraryResourceResolved(ResolvedItinerary(answer));
    } on Object catch (failure) {
      outcome = ItineraryResourceFailed(failure);
    }
    _land(number, outcome);
  }

  /// Moves [key] to the most recent end, read again.
  void _touch(_Key key) {
    _recency
      ..remove(key)
      ..add(key);
  }

  /// Keeps a read's answer where the cache still holds the read, drops its
  /// failure at once, and tells every engine waiting on it.
  void _land(int number, ItineraryResource outcome) {
    final flight = _flights.remove(number);
    if (flight == null) return;
    // An invalidation or the bound may have dropped the read, and a later
    // read replaced it: the entry is then another's, and is left as it is.
    if (_entries[flight.key] case _Reading(
      number: final held,
    ) when held == number) {
      if (outcome case ItineraryResourceResolved(:final itinerary)) {
        _entries[flight.key] = _Answered(itinerary);
      } else {
        _entries.remove(flight.key);
        _recency.remove(flight.key);
      }
    }
    for (final landed in flight.waiting) {
      landed(outcome);
    }
  }
}

/// One answer within a cache: an itinerary on one surface, the surface by its
/// word, `null` for the credential's default.
typedef _Key = (String, String?);

/// What a cache holds for one key: a read in flight, or its answer.
sealed class _Entry {
  const _Entry();
}

/// A read in flight, by its number.
final class _Reading extends _Entry {
  const _Reading(this.number);

  final int number;
}

/// A read's answer, projected once.
final class _Answered extends _Entry {
  const _Answered(this.resolved);

  final ResolvedItinerary resolved;
}

/// One read in flight: the key it reads, and every asker waiting on its
/// answer.
final class _Flight {
  _Flight(this.key, this.waiting);

  final _Key key;
  final List<void Function(ItineraryResource outcome)> waiting;
}

/// One engine watching a cache's answers, held weakly, and what an
/// invalidation of what it watches calls with it.
final class _Watcher<T extends Object> {
  _Watcher(T watcher, this._revalidate) : _watcher = WeakReference<T>(watcher);

  final WeakReference<T> _watcher;
  final void Function(T watcher, String? dropped) _revalidate;

  /// Whether the watcher was let go of and collected.
  bool get isGone => _watcher.target == null;

  /// Whether this is [watcher]'s watch.
  bool holds(Object watcher) => identical(_watcher.target, watcher);

  /// Tells the watcher, where it is still held, that an invalidation dropped
  /// the itinerary [dropped] names, or every one where it is `null`.
  void revalidate(String? dropped) {
    if (_watcher.target case final watcher?) _revalidate(watcher, dropped);
  }
}
