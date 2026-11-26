import '../contracts/data_size_unit.dart';
import 'scale_by_ratio.dart';

const int _byte = 8;
const int _kibibyte = 1024 * _byte;

/// [value] converted from one data size unit to another through the whole
/// number of bits each holds (`geo.units.convert`): eight to a byte, decimal
/// prefixes under the kilo and mega names and binary ones under the kibi and
/// mebi names, so a megabyte is 1,000,000 bytes and a mebibyte 1,048,576.
double convertDataSize(double value, DataSizeUnit from, DataSizeUnit to) =>
    scaleByRatio(value, _bits(from), _bits(to));

int _bits(DataSizeUnit unit) => switch (unit) {
  DataSizeUnit.bit => 1,
  DataSizeUnit.byte => _byte,
  DataSizeUnit.kibibyte => _kibibyte,
  DataSizeUnit.kilobit => 1000,
  DataSizeUnit.kilobyte => 1000 * _byte,
  DataSizeUnit.mebibyte => 1024 * _kibibyte,
  DataSizeUnit.megabit => 1000000,
  DataSizeUnit.megabyte => 1000000 * _byte,
};
