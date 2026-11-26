import 'longest_wait.dart';

/// Reads a `Retry-After` header as the wait it asks for, or returns `null` where it is neither of
/// its two spellings (`transport.errors.retry-after`).
///
/// The first spelling is a count of seconds, digits and nothing else, leading zeros included: a
/// sign, a fraction, an exponent, a hex prefix and a blank value are each ignored rather than
/// coerced, and so is a count past 64 bits. A count longer than a `Duration` holds,
/// 9,223,372,036,855 seconds or more, reads as [longestWait], a wait no budget fits, never a
/// wrapped one. The second is an HTTP date, in the three formats RFC 9110 has a recipient accept,
/// and nothing wider, so an ISO 8601 timestamp is ignored; the wait is how far it lies after
/// [now], in whole seconds rounded up, so a caller who waits it out never comes back early, and a
/// date already past asks for no wait rather than a negative one. Either way the wait is whole
/// seconds.
Duration? parseRetryAfter(String header, DateTime now) {
  final value = _trimmed(header);
  if (value.isNotEmpty && value.codeUnits.every(_isDigit)) {
    final seconds = int.tryParse(value);
    return seconds == null ? null : waitOfSeconds(seconds);
  }
  final date = _parseHttpDate(value, now);
  if (date == null) return null;
  final wait = date.difference(now);
  return wait.isNegative ? Duration.zero : _roundedUp(wait);
}

/// [wait] in whole seconds, a fraction of a second counting as one.
Duration _roundedUp(Duration wait) {
  final micros = wait.inMicroseconds;
  final seconds = micros ~/ Duration.microsecondsPerSecond;
  return Duration(
    seconds: micros % Duration.microsecondsPerSecond == 0
        ? seconds
        : seconds + 1,
  );
}

String _trimmed(String value) {
  var start = 0;
  var end = value.length;
  while (start < end && _isBlank(value.codeUnitAt(start))) {
    start += 1;
  }
  while (end > start && _isBlank(value.codeUnitAt(end - 1))) {
    end -= 1;
  }
  return value.substring(start, end);
}

bool _isBlank(int unit) => unit == 0x20 || unit == 0x09;

bool _isDigit(int unit) => unit >= 0x30 && unit <= 0x39;

const String _shortDays = 'Mon|Tue|Wed|Thu|Fri|Sat|Sun';
const String _longDays =
    'Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday';
const String _monthNames = 'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec';
const String _timeOfDay = '([0-9]{2}):([0-9]{2}):([0-9]{2})';

final List<String> _months = _monthNames.split('|');

/// `Sun, 06 Nov 1994 08:49:37 GMT`, the one format a sender writes today.
final RegExp _imfFixdate = RegExp(
  '^($_shortDays), ([0-9]{2}) ($_monthNames) ([0-9]{4}) $_timeOfDay GMT\$',
);

/// `Sunday, 06-Nov-94 08:49:37 GMT`, obsolete, with a two-digit year.
final RegExp _rfc850Date = RegExp(
  '^($_longDays), ([0-9]{2})-($_monthNames)-([0-9]{2}) $_timeOfDay GMT\$',
);

/// `Sun Nov  6 08:49:37 1994`, obsolete, the day padded with a space and the zone implied.
final RegExp _asctimeDate = RegExp(
  '^($_shortDays) ($_monthNames) ([0-9]{2}| [0-9]) $_timeOfDay ([0-9]{4})\$',
);

DateTime? _parseHttpDate(String value, DateTime now) {
  if (_imfFixdate.firstMatch(value) case final match?) {
    return _instant(
      int.parse(match.group(4) ?? ''),
      match.group(3) ?? '',
      match.group(2) ?? '',
      match.group(5) ?? '',
      match.group(6) ?? '',
      match.group(7) ?? '',
    );
  }
  if (_rfc850Date.firstMatch(value) case final match?) {
    return _instant(
      _fullYear(int.parse(match.group(4) ?? ''), now),
      match.group(3) ?? '',
      match.group(2) ?? '',
      match.group(5) ?? '',
      match.group(6) ?? '',
      match.group(7) ?? '',
    );
  }
  if (_asctimeDate.firstMatch(value) case final match?) {
    return _instant(
      int.parse(match.group(7) ?? ''),
      match.group(2) ?? '',
      (match.group(3) ?? '').trim(),
      match.group(4) ?? '',
      match.group(5) ?? '',
      match.group(6) ?? '',
    );
  }
  return null;
}

/// The year a two-digit year names: the one with those last two digits that lies no more than 50
/// years after [now], as RFC 9110 has a recipient read it.
int _fullYear(int twoDigits, DateTime now) {
  final current = now.toUtc().year;
  final year = current - current % 100 + twoDigits;
  if (year > current + 50) return year - 100;
  if (year <= current - 50) return year + 100;
  return year;
}

DateTime? _instant(
  int year,
  String monthName,
  String dayText,
  String hourText,
  String minuteText,
  String secondText,
) {
  final month = _months.indexOf(monthName) + 1;
  final day = int.parse(dayText);
  final hour = int.parse(hourText);
  final minute = int.parse(minuteText);
  // 60 is the leap second the Internet Message Format allows, and it reads as the next minute.
  final second = int.parse(secondText);
  if (day < 1 || day > _daysIn(year, month)) return null;
  if (hour > 23 || minute > 59 || second > 60) return null;
  return DateTime.utc(year, month, day, hour, minute, second);
}

int _daysIn(int year, int month) => switch (month) {
  2 => (year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)) ? 29 : 28,
  4 || 6 || 9 || 11 => 30,
  _ => 31,
};
