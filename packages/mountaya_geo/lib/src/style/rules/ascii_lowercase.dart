/// [text] with each ASCII capital, `A` to `Z`, written as its small letter, and
/// every other character as it is.
///
/// Where a rule compares words the contract writes in ASCII (a language
/// subtag, a hex colour, an attribute name), only those letters are folded,
/// since a platform's full case mapping differs by platform and by Unicode
/// version, and folds letters such as the dotted capital I that compare as no
/// ASCII word.
String asciiLowercase(String text) {
  final units = text.codeUnits;
  if (!units.any(_isCapital)) return text;
  return String.fromCharCodes([
    for (final unit in units) _isCapital(unit) ? unit + 0x20 : unit,
  ]);
}

bool _isCapital(int unit) => unit >= 0x41 && unit <= 0x5a;
