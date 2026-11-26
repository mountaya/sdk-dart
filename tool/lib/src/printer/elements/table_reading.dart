import 'elements_table_exception.dart';

/// The members of [json], an object of `sdk/elements/` read at [place], every
/// description, a `//` member, left out; refused where [json] is no object,
/// and, where [allowed] is given, where it holds a member [allowed] does not
/// name, so a member a table gains is printed whole or refused, never skipped.
Map<String, Object?> tableMembers(
  Object? json,
  String place, {
  Set<String>? allowed,
}) {
  if (json is! Map<String, Object?>) {
    throw ElementsTableException(
      'sdk/elements/$place is ${kindOf(json)}, where an object stands',
    );
  }
  for (final key in json.keys) {
    if (key == '//') continue;
    if (allowed != null && !allowed.contains(key)) {
      throw ElementsTableException(
        'sdk/elements/$place holds `$key`, which this printer has no place '
        'for',
      );
    }
  }
  return {
    for (final MapEntry(:key, :value) in json.entries)
      if (key != '//') key: value,
  };
}

/// What kind of JSON value [json] is, as a refusal names it.
String kindOf(Object? json) => switch (json) {
  null => 'null',
  bool() => 'a boolean',
  num() => 'a number',
  String() => 'a string',
  List<Object?>() => 'a list',
  _ => 'an object',
};

/// Refuses a language [code] no wire spells: two or three small ASCII
/// letters, read at [place].
void checkLanguage(String code, String place) {
  if (!RegExp(r'^[a-z]{2,3}$').hasMatch(code)) {
    throw ElementsTableException(
      'sdk/elements/$place names a language `$code` no wire spells',
    );
  }
}
