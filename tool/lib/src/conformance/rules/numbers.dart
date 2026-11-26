/// [json] with every `{"$number": ...}` replaced by the number it names.
///
/// `NaN`, `Infinity` and `-Infinity` are the only values the contract writes there; any other
/// is a [FormatException], since `check:sdk` refuses it.
Object? decodeNumbers(Object? json) {
  if (json is Map<String, Object?>) {
    if (json.length == 1 && json.containsKey(r'$number')) {
      return switch (json[r'$number']) {
        'NaN' => double.nan,
        'Infinity' => double.infinity,
        '-Infinity' => double.negativeInfinity,
        final other => throw FormatException(
          r'unknown $number: '
          '$other',
        ),
      };
    }
    return {
      for (final entry in json.entries) entry.key: decodeNumbers(entry.value),
    };
  }
  if (json is List<Object?>) {
    return [for (final item in json) decodeNumbers(item)];
  }
  return json;
}
