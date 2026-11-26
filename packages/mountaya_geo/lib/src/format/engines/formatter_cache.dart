/// The one cache every formatter Geo builds comes from, bounded because a
/// cache keyed by locale grows with every locale a reader passes through.
///
/// A formatter is costly to build, so each is kept under the key that
/// describes it, and the one read longest ago is dropped once the cache holds
/// more than [capacity]. A formatter is configured once, when it is built, and
/// never changed after, so a held one answers as a fresh one would.
final class FormatterCache {
  /// A cache holding [capacity] formatters at most.
  FormatterCache({this.capacity = 32});

  /// The cache the formatting rules share.
  static final FormatterCache shared = FormatterCache();

  /// The most formatters the cache holds.
  final int capacity;

  /// The formatters held, the one read longest ago first.
  final Map<String, Object> _held = {};

  /// The formatter held under [key], built by [build] where none of type [T]
  /// is held.
  T read<T extends Object>(String key, T Function() build) {
    final held = _held.remove(key);
    if (held is T) {
      _held[key] = held;
      return held;
    }
    final built = build();
    _held[key] = built;
    while (_held.length > capacity) {
      _held.remove(_held.keys.first);
    }
    return built;
  }
}
