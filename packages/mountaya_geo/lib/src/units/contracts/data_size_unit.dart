/// A unit an amount of data is stated in.
///
/// The bit, the byte and their decimal multiples are spelled by their ECMA-402
/// identifiers and take decimal prefixes, so a kilobyte is 1,000 bytes and a
/// megabit 1,000,000 bits. [kibibyte] and [mebibyte] are the binary units,
/// 1,024 bytes and 1,024 kibibytes, under their IEC names, which ECMA-402 does
/// not list; the contract states its body ceilings in them.
enum DataSizeUnit {
  /// A single binary digit, the smallest unit.
  bit('bit'),

  /// Eight bits.
  byte('byte'),

  /// 1,024 bytes.
  kibibyte('kibibyte'),

  /// 1,000 bits.
  kilobit('kilobit'),

  /// 1,000 bytes.
  kilobyte('kilobyte'),

  /// 1,024 kibibytes, 1,048,576 bytes.
  mebibyte('mebibyte'),

  /// 1,000,000 bits.
  megabit('megabit'),

  /// 1,000,000 bytes.
  megabyte('megabyte');

  const DataSizeUnit(this.id);

  /// The contract's unit id, as `geo/units-convert.json` spells it.
  final String id;
}
