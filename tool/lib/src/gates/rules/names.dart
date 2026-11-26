/// Whether [name] is snake_case: lowercase words of letters and digits joined by `_`.
bool isSnakeCase(String name) =>
    RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$').hasMatch(name);

/// Whether [name] is UpperCamelCase.
bool isUpperCamelCase(String name) =>
    RegExp(r'^[A-Z][A-Za-z0-9]*$').hasMatch(name);

/// Whether [name] is lowerCamelCase.
bool isLowerCamelCase(String name) =>
    RegExp(r'^[a-z][A-Za-z0-9]*$').hasMatch(name);

/// Splits a camel-cased name into its words: `onCameraChanged` is `on`, `Camera`, `Changed`.
///
/// A run of capitals stays one word, its last capital starting the next word where a lowercase
/// letter follows: `IOStream` is `IO`, `Stream`.
List<String> camelWords(String name) {
  final words = <String>[];
  final buffer = StringBuffer();
  bool isUpper(String character) =>
      character.toUpperCase() == character &&
      character.toLowerCase() != character;
  bool isLower(String character) =>
      character.toLowerCase() == character &&
      character.toUpperCase() != character;
  for (var index = 0; index < name.length; index += 1) {
    final character = name[index];
    if (character == '_' || character == r'$') {
      if (buffer.isNotEmpty) words.add(buffer.toString());
      buffer.clear();
      continue;
    }
    var startsWord = false;
    if (index > 0 && isUpper(character)) {
      final previous = name[index - 1];
      final next = index + 1 < name.length ? name[index + 1] : '';
      startsWord = !isUpper(previous) || (next.isNotEmpty && isLower(next));
    }
    if (startsWord && buffer.isNotEmpty) {
      words.add(buffer.toString());
      buffer.clear();
    }
    buffer.write(character);
  }
  if (buffer.isNotEmpty) words.add(buffer.toString());
  return words;
}

/// The snake_case spelling of a camel-cased [name]: `ItinerarySegmentTable` is
/// `itinerary_segment_table`.
String snakeCase(String name) =>
    camelWords(name).map((word) => word.toLowerCase()).join('_');

/// Whether a file named [stem] is named after the declaration [name]: its snake_case spelling,
/// read with or without the underscores between words, so `geojson.dart` names `GeoJson`.
bool namesFile(String stem, String name) {
  final bare = name.replaceFirst(RegExp(r'^_+'), '');
  if (bare.isEmpty) return false;
  final snake = snakeCase(bare);
  return stem == snake || stem.replaceAll('_', '') == snake.replaceAll('_', '');
}

/// The acronym longer than two letters [name] spells in capitals, or `null` where it spells
/// none.
///
/// Effective Dart writes such an acronym as a word: `HttpClient`, `loadHttpUrl`. A run of
/// capitals followed by a lowercase letter ends one capital early, so `IOStream` spells `IO`.
String? capitalAcronym(String name) {
  for (final match in RegExp('[A-Z]+').allMatches(name)) {
    final run = match[0] ?? '';
    final followedByLower =
        match.end < name.length && RegExp('[a-z]').hasMatch(name[match.end]);
    final acronym = followedByLower ? run.substring(0, run.length - 1) : run;
    if (acronym.length > 2) return acronym;
  }
  return null;
}
