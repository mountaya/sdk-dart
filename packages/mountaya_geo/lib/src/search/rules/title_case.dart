import '../../camera/rules/names_place.dart';
import '../contracts/search_label.dart';
import '../contracts/search_row_secondary.dart';
import '../contracts/search_row_text.dart';
import '../contracts/search_wording.dart';

/// What joins the tokens of a second line, so every kind of result reads with
/// one rhythm: a middle dot between spaces (`geo.search.describe`).
const String tokenSeparator = ' · ';

/// The first regional indicator symbol, which stands for the letter A.
const int _regionalIndicatorA = 0x1f1e6;

/// [value], a raw wire or OpenStreetMap value, as a reader reads it: each
/// underscore a space and the first character a capital, so
/// `demanding_mountain_hiking` reads `Demanding mountain hiking`.
///
/// The first UTF-16 unit is written as Dart's capital of it.
String titleCase(String value) {
  if (value.isEmpty) return value;
  final cleaned = value.replaceAll('_', ' ');
  return cleaned.substring(0, 1).toUpperCase() + cleaned.substring(1);
}

/// The word [label] reads as for the reader: the host's, or [fallback] where
/// the host has none.
String wordFor(SearchLabel label, String fallback, SearchWording wording) {
  final word = wording.resolveLabel(label);
  return word == null || word.isEmpty ? fallback : word;
}

/// [tokens] that are words, joined by [tokenSeparator].
String joinTokens(List<String?> tokens) => [
  for (final token in tokens)
    if (token != null && token.isNotEmpty) token,
].join(tokenSeparator);

/// [token], or nothing where it would repeat [name], the row's title, without
/// regard to case.
String suppressIfMatchesName(String? token, String name) =>
    token == null || token.isEmpty || token.toLowerCase() == name.toLowerCase()
    ? ''
    : token;

/// The flag of the country an ISO 3166-1 alpha-2 [code] names, its two
/// regional indicators, or nothing for a code that is not two ASCII letters.
String countryFlag(String? code) {
  if (code == null || code.length != 2) return '';
  final flag = StringBuffer();
  for (final unit in code.codeUnits) {
    final capital = unit >= 0x61 && unit <= 0x7a ? unit - 0x20 : unit;
    if (capital < 0x41 || capital > 0x5a) return '';
    flag.writeCharCode(_regionalIndicatorA + capital - 0x41);
  }
  return flag.toString();
}

/// A country as a second line states it: its name then its flag, either
/// alone, or nothing.
String countryToken(String? code, String? name) {
  final flag = countryFlag(code);
  if (name != null && name.isNotEmpty) {
    return flag.isEmpty ? name : '$name $flag';
  }
  return flag;
}

/// The `[longitude, latitude]` of [position] where it names a place, else
/// `null`.
///
/// An altitude the wire's point carries is no part of the place a payload moves
/// a map to, so it is dropped, as in every SDK.
List<double>? placeOrNull(List<double>? position) {
  if (position == null || !namesPlace(position)) return null;
  return position.length == 2 ? position : [position[0], position[1]];
}

/// [box] where it is four finite numbers, else `null`.
List<double>? boxOrNull(List<double>? box) =>
    box != null && box.length == 4 && box.every((edge) => edge.isFinite)
    ? box
    : null;

/// [text] as a second line, or none where it says nothing.
SearchRowSecondary? textSecondary(String? text) =>
    text == null || text.isEmpty ? null : SearchRowText(text);
