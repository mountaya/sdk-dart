import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../i18n/contracts/elements_scope.dart';
import '../../i18n/contracts/word_bundle.dart';

/// The name of a service, [amenity], for a reader of [scope]
/// (`geo.profile.waypoint-card`, `geo.profile.amenity-filter`): the word its
/// `amenities` section holds for it, else the English one of the elements' own
/// words, else the service's own value.
///
/// The vocabulary is open, and an itinerary served by a newer deployment
/// carries values no words name, so `hot-meal` is a better label than nothing.
/// It is the one lookup behind every surface that names a service: a stack's
/// label, a table's cell and its filter chips, and a card.
String amenityName(rest_schema.WaypointAmenity amenity, ElementsScope scope) {
  final path = ['amenities', amenity];
  return _textAt(path, scope.words) ??
      _textAt(path, WordBundle.elements.english) ??
      amenity;
}

/// The text [words] holds at [path], or `null` where it holds none there.
String? _textAt(List<String> path, Map<String, Object?> words) {
  Object? node = words;
  for (final key in path) {
    if (node is! Map<String, Object?>) return null;
    node = node[key];
  }
  return node is String ? node : null;
}
