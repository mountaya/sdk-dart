import 'power_of_ten.dart';

/// The digits a group holds, the first grouping separator standing after this
/// many past the least.
const int _groupDigits = 3;

/// Whether [value], a number as it is written, its rounding already done, is
/// written with grouping separators in a language whose minimum grouping
/// digits are [minimumGroupingDigits], as CLDR's `minimumGroupingDigits` says:
/// the first group holds that many digits at the least, so a language of 1
/// groups from 1,000 and one of 2 from 10,000.
///
/// It is the one statement of the rule, read by the unit table's languages and
/// by a locale's own number text alike.
bool isGrouped(double value, int minimumGroupingDigits) =>
    value.abs() >= powerOfTen(_groupDigits + minimumGroupingDigits - 1);
