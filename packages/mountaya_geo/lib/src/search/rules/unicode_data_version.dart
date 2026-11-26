/// The version of the Unicode Character Database the search's fold reads
/// (`geo.search.highlight`), the same on every host.
///
/// Dart's core libraries carry no normaliser, and a platform's would differ by
/// host and by release, so the tables the fold reads are this repository's
/// own, extracted from `UnicodeData.txt` and `DerivedNormalizationProps.txt`
/// of this version and written as data (SPEC.md section 8):
/// `canonicalDecompositionTable`, `canonicalCombiningClassTable` and
/// `combiningMarkTable`. A character the version does not assign has no
/// decomposition, a combining class of 0 and no mark, as an older normaliser
/// reads it.
const String unicodeDataVersion = '16.0.0';
