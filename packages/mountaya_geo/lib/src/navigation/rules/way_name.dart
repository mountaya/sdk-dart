/// The name the API writes for a way that has none.
const String _unnamedWay = '-';

/// The name of the way a step follows, or `null` where the way has none: an
/// empty name and the `-` the API writes for an unnamed way are no name, and
/// any other is kept as written, white space included
/// (`geo.navigation.steps`).
///
/// A name is compared by its UTF-16 code units, as every text Geo matches is.
String? wayName(String? name) =>
    name == null || name.isEmpty || name == _unnamedWay ? null : name;
