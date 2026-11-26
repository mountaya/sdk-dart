import '../contracts/field_selection.dart';

/// Returns the GraphQL document that selects [selection] from the operation [name], whose `input`
/// argument has the GraphQL type [inputType] (`sdk/SPEC.md` section 5).
///
/// The bytes are contract, since the persisted-query digest is taken over them: two spaces to a
/// level and one field to a line, in the selection's order, the operation named after its field
/// with the first letter upper-cased, and a single newline at the end.
String queryDocument(String name, String inputType, FieldSelection selection) {
  final named = name.isEmpty
      ? name
      : '${name[0].toUpperCase()}${name.substring(1)}';
  final buffer = StringBuffer()
    ..write('query $named(\$input: $inputType) {\n')
    ..write('  $name(input: \$input) {\n');
  _write(buffer, selection, 2);
  buffer.write('  }\n}\n');
  return buffer.toString();
}

void _write(StringBuffer buffer, FieldSelection selection, int depth) {
  final indent = '  ' * depth;
  for (final MapEntry(key: name, value: beneath) in selection.entries) {
    if (beneath is Map<String, Object?>) {
      buffer.write('$indent$name {\n');
      _write(buffer, beneath, depth + 1);
      buffer.write('$indent}\n');
    } else {
      buffer.write('$indent$name\n');
    }
  }
}
