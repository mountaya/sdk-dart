import 'package:flutter/foundation.dart';
import 'package:mountaya_client/rest_schema.dart' as rest_schema;
import 'package:mountaya_geo/mountaya_geo.dart';

import '../contracts/itinerary_drawing.dart';
import 'engine_listenable.dart';

/// How a data element reads its itinerary: through the [ItineraryResourceEngine] the app hands
/// it, which it never closes, or through one it builds over the app's [ItineraryResourceCache]
/// for an id, which it owns, asks again as the question changes, and closes in [close].
///
/// It reads the engine through `asValueListenable()`, and hands each failure the engine shows
/// to the element's handler once, a read asked again that fails in turn included.
final class ItineraryReading {
  /// A reading through [engine], or through one built over [cache] for [itineraryId] on
  /// [surface] where the app hands no engine, handing each failure to [onError].
  ItineraryReading({
    ItineraryResourceEngine? engine,
    ItineraryResourceCache? cache,
    String? itineraryId,
    rest_schema.ReadSurface? surface,
    this.onError,
  }) {
    _ask(engine, cache, itineraryId, surface);
  }

  static final ValueListenable<ItineraryResource> _idle = ValueNotifier(
    const ItineraryResourceIdle(),
  );

  ItineraryResourceEngine? _engine;
  bool _owns = false;
  ValueListenable<ItineraryResource> _resources = _idle;
  ItineraryResourceCache? _cache;
  String? _itineraryId;
  rest_schema.ReadSurface? _surface;
  Object? _reported;
  ItineraryDrawing? _drawing;

  /// Called with each failure the engine shows, once; the element sets the handler it was last
  /// built with.
  ValueChanged<Object>? onError;

  /// The drawing last made by [drawingOf], or `null` before any.
  ItineraryDrawing? get drawing => _drawing;

  /// The drawing of [resource] along the chain of [legs], kept while it shows the same
  /// itinerary along the same chain, so a rebuild that changes neither builds none.
  ItineraryDrawing drawingOf(
    ItineraryResource resource, [
    List<ItineraryLeg>? legs,
  ]) {
    final resolved = switch (resource) {
      ItineraryResourceResolved(:final itinerary) => itinerary,
      _ => null,
    };
    final held = _drawing;
    if (held != null && held.isOf(resolved, legs)) return held;
    return _drawing = ItineraryDrawing(resolved, legs);
  }

  /// The itinerary as the engine shows it, for a `ValueListenableBuilder`.
  ValueListenable<ItineraryResource> get resources => _resources;

  /// The itinerary the engine shows, `null` while there is none to draw.
  ResolvedItinerary? get resolved => switch (_resources.value) {
    ItineraryResourceResolved(:final itinerary) => itinerary,
    _ => null,
  };

  /// Whether the itinerary is being read.
  bool get isResolving => _resources.value is ItineraryResourceResolving;

  /// Reads through what the element is handed now, and answers whether the question changed: a
  /// new engine, or, for an engine of its own, another cache, id or surface.
  bool update({
    ItineraryResourceEngine? engine,
    ItineraryResourceCache? cache,
    String? itineraryId,
    rest_schema.ReadSurface? surface,
  }) {
    if (engine != null) {
      if (identical(engine, _engine) && !_owns) return false;
      _ask(engine, cache, itineraryId, surface);
      return true;
    }
    if (_owns &&
        identical(cache, _cache) &&
        itineraryId == _itineraryId &&
        surface == _surface) {
      return false;
    }
    if (_owns && cache != null) {
      _cache = cache;
      _itineraryId = itineraryId;
      _surface = surface;
      _engine?.configure(cache, itineraryId, surface: surface);
      _tell();
      return true;
    }
    _ask(null, cache, itineraryId, surface);
    return true;
  }

  /// Closes the engine where it is the element's own; one the app handed stays open.
  void close() {
    _resources.removeListener(_tell);
    if (_owns) _engine?.close();
    _engine = null;
    _owns = false;
    _resources = _idle;
  }

  void _ask(
    ItineraryResourceEngine? engine,
    ItineraryResourceCache? cache,
    String? itineraryId,
    rest_schema.ReadSurface? surface,
  ) {
    close();
    _cache = cache;
    _itineraryId = itineraryId;
    _surface = surface;
    if (engine != null) {
      _engine = engine;
    } else if (cache != null) {
      _engine = ItineraryResourceEngine(
        cache,
        itineraryId: itineraryId,
        surface: surface,
      );
      _owns = true;
    }
    _resources = _engine?.asValueListenable() ?? _idle;
    _resources.addListener(_tell);
    _tell();
  }

  /// Hands a failure the engine shows to [onError], once.
  void _tell() {
    if (_resources.value case ItineraryResourceFailed(:final cause)) {
      if (identical(cause, _reported)) return;
      _reported = cause;
      onError?.call(cause);
    } else {
      _reported = null;
    }
  }
}
