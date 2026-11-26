/// The language a locale that is no language tag is read in.
const String fallbackLanguage = 'en';

/// A well-formed language tag: a language of two to eight letters, then
/// subtags of one to eight.
final RegExp _languageTagPattern = RegExp(
  r'^[A-Za-z]{2,8}(-[A-Za-z0-9]{1,8})*$',
);

/// [locale] as the language tag the locale services are handed.
///
/// An underscore parts two subtags as a hyphen does, which is how a platform
/// spells a locale and how the API reads the `Accept-Language` header it
/// answers in, and a value that is no language tag, the empty string included,
/// reads as [fallbackLanguage]. The locale is always an argument, never an
/// ambient default.
String languageTag(String locale) {
  final hyphenated = locale.replaceAll('_', '-');
  return _languageTagPattern.hasMatch(hyphenated)
      ? hyphenated
      : fallbackLanguage;
}
