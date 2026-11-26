/// The contract's anchored timestamp rule (`transport.dates.reviver`): a value the contract
/// declares a date-time is read as a [DateTime] in UTC only where it is a full ISO 8601
/// timestamp carrying a zone, and written in UTC to the millisecond.
///
/// The anchor is published, so a rule that holds a timestamp as text reads it as the wire is
/// read, as Geo reads a place's `date` field, and as `sdk-swift` publishes it.
library;

export 'rules/parse_timestamp.dart' show parseTimestamp;
