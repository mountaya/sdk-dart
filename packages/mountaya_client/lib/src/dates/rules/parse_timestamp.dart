/// The contract's anchor (`sdk/SPEC.md` section 4): a whole value that is a full ISO 8601
/// timestamp carrying a zone.
///
/// A date, an upper-case `T`, a time to the second with an optional fraction of any length,
/// then an upper-case `Z` or an offset with its colon, and nothing before or after. Every field
/// but the day is held to its range here, so a second of 60 is refused, and an offset reaches
/// 23:59.
/// Each edge the contract leaves open is resolved toward refusal, as `CONTRACT-GAPS.md` in
/// `sdk-swift` records.
final RegExp _anchor = RegExp(
  r'^[0-9]{4}-(?:0[1-9]|1[0-2])-[0-9]{2}T(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]'
  r'(?:\.[0-9]+)?(?:Z|[+-](?:[01][0-9]|2[0-3]):[0-5][0-9])$',
);

/// Returns the instant [value] names, in UTC, where it is a full timestamp with a zone, and
/// `null` where it is anything else (`transport.dates.reviver`).
///
/// It is the anchor every date the client decodes is read by, published so a rule that holds a
/// timestamp as text reads it as the wire is read. A month past 12, a day past its month's last,
/// the hour 24, a minute or a second of 60 and an offset past 23:59 name no instant, where
/// [DateTime.parse] carries them into a later one.
///
/// The anchor is checked before [DateTime.parse] sees the value, because that parser also takes
/// a date alone and a space where the `T` goes, which the anchor does not; and the day is held to
/// its month, because that parser carries the thirtieth of February into March. A [DateTime]
/// holds microseconds, and the parser truncates a longer fraction to six digits, which is the
/// precision kept: digits past it are dropped, never rounded.
DateTime? parseTimestamp(String value) {
  if (!_anchor.hasMatch(value)) return null;
  final year = int.parse(value.substring(0, 4));
  final month = int.parse(value.substring(5, 7));
  final day = int.parse(value.substring(8, 10));
  if (day < 1 || day > DateTime.utc(year, month + 1, 0).day) return null;
  return DateTime.parse(value).toUtc();
}
