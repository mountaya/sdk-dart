import '../contracts/declared_api.dart';

/// Whether [api] declares [published], a name of the registry's Dart column, spelled exactly as
/// the baselines print it (SPEC.md section 5): the registry records this SDK's own spelling, so
/// no reading stands between the two.
///
/// A `Name` is a type, a typedef among them and an extension never; a `name` is a top-level
/// function, constant or variable; and a `Type.member` is a member printed under a type of that
/// name, a named constructor by the name after its dot, or under the type a typedef of that name
/// stands for, since the baseline prints a typedef without the members of what it names.
bool declaresPublishedName(DeclaredApi api, String published) {
  final dot = published.indexOf('.');
  if (dot < 0) {
    if (published.isEmpty) return false;
    final first = published[0];
    if (first == first.toUpperCase()) {
      return api.types.any(
        (type) => type.kind != 'extension' && type.name == published,
      );
    }
    return api.functions.contains(published);
  }
  final typeName = published.substring(0, dot);
  final memberName = published.substring(dot + 1);
  for (final type in api.types) {
    if (type.kind == 'extension' || type.name != typeName) continue;
    if (type.members.contains(memberName)) return true;
    final aliasOf = type.aliasOf;
    if (aliasOf == null) continue;
    for (final target in api.types) {
      if (target.kind != 'typedef' &&
          target.name == aliasOf &&
          target.members.contains(memberName)) {
        return true;
      }
    }
  }
  return false;
}
