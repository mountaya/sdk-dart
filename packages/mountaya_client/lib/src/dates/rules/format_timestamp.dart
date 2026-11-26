/// Returns [value] as a request writes a timestamp: in UTC, to the millisecond,
/// `2026-03-14T09:26:53.000Z`.
///
/// The digits past the millisecond are dropped, never rounded, so `.999999` is written `.999`
/// and never as the next second. Three fraction digits are always written, so one instant is
/// always one spelling. A year outside 0 to 9999, which RFC 3339 cannot write, is written with
/// a sign and six digits, as ISO 8601's expanded form spells it.
String formatTimestamp(DateTime value) {
  final utc = value.toUtc();
  final year = utc.year;
  final yearText = year >= 0 && year <= 9999
      ? year.toString().padLeft(4, '0')
      : '${year < 0 ? '-' : '+'}${year.abs().toString().padLeft(6, '0')}';
  return '$yearText-${_two(utc.month)}-${_two(utc.day)}'
      'T${_two(utc.hour)}:${_two(utc.minute)}:${_two(utc.second)}'
      '.${utc.millisecond.toString().padLeft(3, '0')}Z';
}

String _two(int value) => value.toString().padLeft(2, '0');
