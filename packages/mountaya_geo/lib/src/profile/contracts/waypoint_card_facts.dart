import 'package:meta/meta.dart';

import '../../data/contracts/waypoint_details_photo.dart';
import '../../geodesy/rules/geo_equals.dart';
import 'waypoint_card_facts_line.dart';
import 'waypoint_card_facts_media_link.dart';
import 'waypoint_card_facts_service.dart';
import 'waypoint_field.dart';

/// Everything a card about one place states, in the order a card states it,
/// before any of it is drawn (`geo.profile.waypoint-card`): its headline, its
/// services by name, when it can be used, how to reach it, its fields, its
/// links and its photos, each label a word of the reader's scope and each
/// figure written for the reader's units, and whether it states nothing at
/// all.
///
/// Two are equal where every member is.
@immutable
final class WaypointCardFacts {
  /// The facts a card states.
  const WaypointCardFacts({
    required this.headline,
    required this.services,
    required this.timing,
    required this.contact,
    required this.fields,
    required this.links,
    required this.photos,
    required this.isEmpty,
  });

  /// The line under the place's name: its author's description, or the
  /// summary its record assembles, `null` where neither says anything.
  final String? headline;

  /// The services the place offers, in its order, each named.
  final List<WaypointCardFactsService> services;

  /// When the place can be used: its cut-off, through the caller's formatter
  /// alone, then its planned stop.
  final List<WaypointCardFactsLine> timing;

  /// How to reach the place: opening hours, address, phone, email, website and
  /// booking page.
  final List<WaypointCardFactsLine> contact;

  /// The fields the place's author published, each written by its declared
  /// format.
  final List<WaypointField> fields;

  /// The place's media links, each with the address it may be anchored by.
  final List<WaypointCardFactsMediaLink> links;

  /// The place's photos a renderer may load, each at an address read past its
  /// white space, a photo at any other address left out.
  final List<WaypointDetailsPhoto> photos;

  /// Whether the place states no fact at all, its description apart.
  final bool isEmpty;

  @override
  bool operator ==(Object other) =>
      other is WaypointCardFacts &&
      other.headline == headline &&
      geoEquals(other.services, services) &&
      geoEquals(other.timing, timing) &&
      geoEquals(other.contact, contact) &&
      geoEquals(other.fields, fields) &&
      geoEquals(other.links, links) &&
      geoEquals(other.photos, photos) &&
      other.isEmpty == isEmpty;

  @override
  int get hashCode => Object.hash(
    headline,
    geoHash(services),
    geoHash(timing),
    geoHash(contact),
    geoHash(fields),
    geoHash(links),
    geoHash(photos),
    isEmpty,
  );

  @override
  String toString() =>
      'WaypointCardFacts(headline: $headline, services: $services, '
      'timing: $timing, contact: $contact, fields: $fields, links: $links, '
      'photos: $photos, isEmpty: $isEmpty)';
}
