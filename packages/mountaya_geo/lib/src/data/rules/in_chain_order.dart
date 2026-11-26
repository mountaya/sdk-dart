/// The [entries] of a chain in the order the chain runs, by the ordinal
/// [position] reads off each, two at one position in the order they are
/// listed.
///
/// An itinerary's segments and its waypoints each carry such a position, and
/// a chain held after a local edit may arrive in another order: a reader that
/// walked it as it came would draw it out of order. Dart's own sort is not
/// stable, so the listed order breaks a tie.
List<E> inChainOrder<E>(List<E> entries, int Function(E entry) position) {
  final indexes = [for (var index = 0; index < entries.length; index++) index];
  indexes.sort((a, b) {
    final byPosition = position(entries[a]).compareTo(position(entries[b]));
    return byPosition != 0 ? byPosition : a.compareTo(b);
  });
  return [for (final index in indexes) entries[index]];
}
