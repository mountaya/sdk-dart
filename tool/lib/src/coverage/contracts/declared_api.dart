/// One type the API baselines under `tool/api/` declare, with the members printed under it.
final class DeclaredType {
  /// A type named [name], of [kind], declaring [members].
  const DeclaredType({
    required this.name,
    required this.kind,
    required this.members,
    this.aliasOf,
  });

  /// The type's name, as the baseline prints it.
  final String name;

  /// What the baseline says it is: `class`, `enum`, `mixin`, `extension type`, `extension` or
  /// `typedef`.
  final String kind;

  /// Each member's name: a field, a getter, a setter, a method, an enum value, and a named
  /// constructor by the name after its dot.
  ///
  /// The unnamed constructor has none.
  final Set<String> members;

  /// The name of the type a typedef names, without its type arguments; `null` for every
  /// other declaration, a typedef of a function type included.
  final String? aliasOf;
}

/// What the API baselines under `tool/api/` declare, which the published names of the
/// registry are read against (SPEC.md section 9).
final class DeclaredApi {
  /// The [types] and the top-level [functions] the baselines declare.
  const DeclaredApi({required this.types, required this.functions});

  /// Every type, in the order the baselines print them.
  final List<DeclaredType> types;

  /// Every top-level function, constant and variable, by name.
  final Set<String> functions;
}
