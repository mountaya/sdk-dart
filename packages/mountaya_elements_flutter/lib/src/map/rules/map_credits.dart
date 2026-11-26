import '../contracts/credited_source.dart';

/// The credit every map carries, the `mountayaCredit` the attribution fixture
/// declares: markup a renderer shows as it shows its own, a link to Mountaya.
///
/// The `&copy;` entity is the one the Tile API writes on every Mountaya source,
/// so a source stating it adds no second credit.
const String mountayaCredit =
    '<a href="https://mountaya.com/" target="_blank">&copy; Mountaya</a>';

/// Answers the credits a map shows (`map.style.attribution`): Mountaya's
/// first, then each source the map draws by the credit it states, in the
/// order [sources] lists them.
///
/// Each credit is shown once, compared by its exact text, so a Mountaya
/// source stating Mountaya's credit adds nothing and two spellings of one
/// credit are two credits. A credit that is absent, empty or white space
/// alone is left out, and so is the credit of a source no layer draws.
List<String> mapCredits(List<CreditedSource> sources) {
  final credits = [mountayaCredit];
  for (final source in sources) {
    final credit = source.attribution;
    if (credit == null || !source.isDrawn) continue;
    if (credit.trim().isEmpty || credits.contains(credit)) continue;
    credits.add(credit);
  }
  return credits;
}
