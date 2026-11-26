/// A clock: whole minutes, a colon, and two digits of seconds under 60.
final RegExp _clockPattern = RegExp(r'^([0-9]+):([0-5][0-9])$');

/// A bare number of minutes, with a dot or a comma before its decimals.
final RegExp _bareMinutesPattern = RegExp(r'^[0-9]+(?:[.,][0-9]+)?$');

/// The seconds in a minute.
const double _secondsPerMinute = 60;

/// A pace typed as text read back into decimal minutes, after trimming the
/// white space at its ends (`geo.profile.pace-clock`).
///
/// It reads `m:ss`, the minutes any number of digits and the seconds exactly
/// two under 60, so `13:20` is 13.333 and `4:05` is 4.083, or a bare number of
/// minutes with a dot or a comma before its decimals, so `13` is 13 and `6,5`
/// is 6.5. Anything else is `null`: `13:5`, which could mean 5 seconds or 50,
/// `13:60`, `1:02:03`, a sign, text, and a pace of no time at all, such as
/// `0:00`. `null` rather than a fallback, because a pace the caller could not
/// read must never silently become another one. The digits read are ASCII
/// digits, and the white space trimmed is the set ECMAScript's own trim
/// removes, written out so a value reads the same in every SDK.
double? parsePaceClock(String text) {
  final trimmed = _trimWhiteSpace(text);
  final double minutes;
  if (_clockPattern.firstMatch(trimmed) case final clock?) {
    minutes =
        double.parse(clock.group(1) ?? '') +
        double.parse(clock.group(2) ?? '') / _secondsPerMinute;
  } else if (_bareMinutesPattern.hasMatch(trimmed)) {
    minutes = double.parse(trimmed.replaceAll(',', '.'));
  } else {
    return null;
  }
  return minutes.isFinite && minutes > 0 ? minutes : null;
}

/// [text] past the white space at its ends: the tab, the line feed, the line
/// tabulation, the form feed, the carriage return, every space separator, the
/// line and paragraph separators and the byte order mark.
String _trimWhiteSpace(String text) {
  var start = 0;
  var end = text.length;
  while (start < end && _isWhiteSpace(text.codeUnitAt(start))) {
    start += 1;
  }
  while (end > start && _isWhiteSpace(text.codeUnitAt(end - 1))) {
    end -= 1;
  }
  return text.substring(start, end);
}

/// Whether the code unit [unit] is white space as [_trimWhiteSpace] reads it.
bool _isWhiteSpace(int unit) =>
    (unit >= 0x09 && unit <= 0x0D) ||
    unit == 0x20 ||
    unit == 0xA0 ||
    unit == 0x1680 ||
    (unit >= 0x2000 && unit <= 0x200A) ||
    unit == 0x2028 ||
    unit == 0x2029 ||
    unit == 0x202F ||
    unit == 0x205F ||
    unit == 0x3000 ||
    unit == 0xFEFF;
