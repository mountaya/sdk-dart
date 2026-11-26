import 'package:mountaya_client/rest_schema.dart' as rest_schema;

import '../../data/contracts/waypoint_details.dart';
import '../../data/contracts/waypoint_details_link.dart';
import '../../data/contracts/waypoint_details_photo.dart';
import '../../data/contracts/waypoint_details_property.dart';
import '../../i18n/contracts/elements_scope.dart';
import '../../i18n/rules/filled_text.dart';
import '../../style/rules/trim_white_space.dart';
import '../../units/contracts/unit_preferences.dart';
import '../contracts/waypoint_card_facts.dart';
import '../contracts/waypoint_card_facts_line.dart';
import '../contracts/waypoint_card_facts_media_link.dart';
import '../contracts/waypoint_card_facts_service.dart';
import '../contracts/waypoint_field.dart';
import 'amenity_name.dart';
import 'format_duration.dart';
import 'is_web_address.dart';
import 'waypoint_property_link.dart';
import 'waypoint_property_value.dart';

/// The middle dot between two spaces a summary's two clauses are parted by.
const String _summarySeparator = ' · ';

/// Everything a card about a place says, in the order a card says it, from
/// what the place records, [details] (`geo.profile.waypoint-card`), its words
/// the reader's [scope]'s and its figures written for [units].
///
/// Its services by name (`amenityName`), a service the scope's words hold no
/// name for named by its own value. Its timing: the cut-off only through
/// [formatCutoffAt], since an instant needs a time zone only the caller
/// holds, then the planned stop as `formatDuration` writes it, a stop that
/// rounds to no minute taking no line. Its contact lines as opening hours,
/// address, phone, email, website and booking page, a phone carrying `tel:`
/// and an email `mailto:` before its value, and a website and a booking page
/// carrying the address they read as past their white space, leaving the app,
/// only where it is a web address (`isWebAddress`), any other stated as text.
/// Its fields by their declared format (`waypointPropertyValue`), a `url`
/// field anchored only where its value is a web address
/// (`waypointPropertyLink`). Its links, each anchored only where its address
/// is a web address, and its photos at a web address alone. A section with no
/// line states nothing, and the headline is the author's description, else
/// the summary its record assembles in two clauses at most.
WaypointCardFacts waypointCard(
  WaypointDetails? details,
  ElementsScope scope,
  UnitPreferences units, {
  String Function(DateTime cutoffAt)? formatCutoffAt,
}) {
  String word(String key) => scope.word('waypointCard.$key');
  final timing = <WaypointCardFactsLine>[];
  final cutoffAt = details?.timing?.cutoffAt;
  if (cutoffAt != null && formatCutoffAt != null) {
    timing.add(
      WaypointCardFactsLine(
        label: word('cutoff'),
        value: formatCutoffAt(cutoffAt),
      ),
    );
  }
  final stop = formatDuration(details?.timing?.stopDuration?.toDouble(), units);
  if (stop.isNotEmpty) {
    timing.add(WaypointCardFactsLine(label: word('stop'), value: stop));
  }
  final contact = <WaypointCardFactsLine>[];
  if (details?.contact case final lines?) {
    if (lines.openingHours case final hours?) {
      contact.add(
        WaypointCardFactsLine(label: word('openingHours'), value: hours),
      );
    }
    if (lines.address case final address?) {
      contact.add(
        WaypointCardFactsLine(label: word('address'), value: address),
      );
    }
    if (lines.phone case final phone?) {
      contact.add(
        WaypointCardFactsLine(
          label: word('phone'),
          value: phone,
          href: 'tel:$phone',
        ),
      );
    }
    if (lines.email case final email?) {
      contact.add(
        WaypointCardFactsLine(
          label: word('email'),
          value: email,
          href: 'mailto:$email',
        ),
      );
    }
    if (lines.website case final website?) {
      contact.add(_webAddressLine(word('website'), website));
    }
    if (lines.bookingUrl case final booking?) {
      contact.add(_webAddressLine(word('booking'), booking));
    }
  }
  return WaypointCardFacts(
    headline: _cardHeadline(details, scope, units, formatCutoffAt),
    services: [
      for (final amenity
          in details?.amenities ?? const <rest_schema.WaypointAmenity>[])
        WaypointCardFactsService(
          amenity: amenity,
          name: amenityName(amenity, scope),
        ),
    ],
    timing: timing,
    contact: contact,
    fields: [
      for (final property
          in details?.properties ?? const <WaypointDetailsProperty>[])
        WaypointField(
          key: property.key,
          label: property.label,
          value: waypointPropertyValue(
            property,
            units,
            formatInstant: formatCutoffAt,
          ),
          href: waypointPropertyLink(property),
        ),
    ],
    links: [
      for (final link in details?.media?.links ?? const <WaypointDetailsLink>[])
        WaypointCardFactsMediaLink(
          label: link.label,
          url: link.url,
          href: _webAddressOrNull(trimWhiteSpace(link.url)),
        ),
    ],
    photos: [
      for (final photo
          in details?.media?.photos ?? const <WaypointDetailsPhoto>[])
        if (_webAddressOrNull(trimWhiteSpace(photo.url)) case final url?)
          WaypointDetailsPhoto(url: url, caption: photo.caption),
    ],
    isEmpty: _declaresNothing(details),
  );
}

/// [address] where it is a web address, else `null`.
String? _webAddressOrNull(String address) =>
    isWebAddress(address) ? address : null;

/// A website's or a booking page's line: anchored, leaving the app, where its
/// address read past its white space is a web address, and text otherwise.
WaypointCardFactsLine _webAddressLine(String label, String value) {
  final address = trimWhiteSpace(value);
  if (!isWebAddress(address)) {
    return WaypointCardFactsLine(label: label, value: value);
  }
  return WaypointCardFactsLine(
    label: label,
    value: value,
    href: address,
    isExternal: true,
  );
}

/// Whether a place records no fact a card states, its description apart.
bool _declaresNothing(WaypointDetails? details) =>
    (details?.amenities?.isEmpty ?? true) &&
    details?.timing == null &&
    details?.contact == null &&
    (details?.media?.photos?.isEmpty ?? true) &&
    (details?.media?.links?.isEmpty ?? true) &&
    (details?.properties?.isEmpty ?? true);

/// The line under a place's name: its description past the white space at
/// its ends, else at most two clauses, whether it is equipped and one timing
/// fact, the opening hours, else the cut-off where the caller can write one,
/// else the planned stop, parted by a middle dot.
String? _cardHeadline(
  WaypointDetails? details,
  ElementsScope scope,
  UnitPreferences units,
  String Function(DateTime cutoffAt)? formatCutoffAt,
) {
  if (details == null) return null;
  final description = trimWhiteSpace(details.description ?? '');
  if (description.isNotEmpty) return description;
  final clauses = <String>[];
  if (details.amenities?.isNotEmpty ?? false) {
    clauses.add(scope.word('waypointCard.amenities'));
  }
  final hours = details.contact?.openingHours;
  final cutoffAt = details.timing?.cutoffAt;
  if (hours != null && hours.isNotEmpty) {
    clauses.add(
      filledText(scope.word('waypointCard.summary.openingHours'), hours),
    );
  } else if (cutoffAt != null && formatCutoffAt != null) {
    clauses.add(
      filledText(
        scope.word('waypointCard.summary.cutoffAt'),
        formatCutoffAt(cutoffAt),
      ),
    );
  } else {
    final stop = formatDuration(
      details.timing?.stopDuration?.toDouble(),
      units,
    );
    if (stop.isNotEmpty) {
      clauses.add(filledText(scope.word('waypointCard.summary.stop'), stop));
    }
  }
  return clauses.isEmpty ? null : clauses.join(_summarySeparator);
}
