import '../../style/rules/trim_white_space.dart';
import 'is_web_address.dart';

/// The address a card links for [address], one a place records
/// (`geo.profile.web-address`): a contact's website and booking address, a
/// custom field declared `url`, a photo's or a link's address.
///
/// It is the address read past the white space at its ends, where that is one
/// [isWebAddress] accepts, and `null` for any other, which a card states as
/// text and never puts in a link. It is the one answer for every address a
/// card links, so `javascript:` and `data:` reach no link through any of them.
String? linkedWebAddress(String? address) {
  if (address == null) return null;
  final trimmed = trimWhiteSpace(address);
  return isWebAddress(trimmed) ? trimmed : null;
}
