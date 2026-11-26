import 'package:meta/meta.dart';

/// How a place is reached, as a waypoint states it
/// (`geo.data.itinerary-waypoints`): each member the waypoint states, `null`
/// where it states none.
///
/// A website and a booking page are the text the wire answered, as the
/// client's `Url` keeps it, never rewritten: an address with no scheme, and
/// one Dart's `Uri` would write otherwise, lowercasing its scheme and host,
/// dropping a default port, resolving dot segments or escaping a percent sign,
/// are kept exactly as sent. A card anchors one only where `isWebAddress`
/// reads that text as a web address. Two are equal where every member is
/// written alike.
@immutable
final class WaypointDetailsContact {
  /// The contact of a place, each member `null` where it states none.
  const WaypointDetailsContact({
    this.address,
    this.bookingUrl,
    this.email,
    this.openingHours,
    this.phone,
    this.website,
  });

  /// The place's postal address.
  final String? address;

  /// Where the place is booked, the address the wire answered as it wrote
  /// it.
  final String? bookingUrl;

  /// The place's email address.
  final String? email;

  /// When the place is open, as written.
  final String? openingHours;

  /// The place's phone number, as written.
  final String? phone;

  /// The place's web site, the address the wire answered as it wrote it.
  final String? website;

  @override
  bool operator ==(Object other) =>
      other is WaypointDetailsContact &&
      other.address == address &&
      other.bookingUrl == bookingUrl &&
      other.email == email &&
      other.openingHours == openingHours &&
      other.phone == phone &&
      other.website == website;

  @override
  int get hashCode =>
      Object.hash(address, bookingUrl, email, openingHours, phone, website);

  @override
  String toString() =>
      'WaypointDetailsContact(address: $address, bookingUrl: $bookingUrl, '
      'email: $email, openingHours: $openingHours, phone: $phone, '
      'website: $website)';
}
