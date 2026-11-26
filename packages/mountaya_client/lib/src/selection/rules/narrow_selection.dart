import '../../errors/contracts/mountaya_exception.dart';
import '../contracts/field_selection.dart';

/// Returns the part of [tree] that [selection] names, in the tree's order whatever order the
/// caller wrote, or throws `SelectionException` naming the first field the tree does not allow
/// (`transport.data.selection`).
///
/// `true` selects a field whole: an object selected with it is selected with every field of its
/// subtree, as the full selection prints it. A field outside the tree, a value given fields
/// beneath it, an empty block among them, and a selection or a block that names nothing are each
/// refused, so a selection fails where the caller wrote it rather than as a server error.
FieldSelection narrowSelection(FieldSelection tree, FieldSelection selection) =>
    _narrow(tree, selection, const []);

FieldSelection _narrow(
  FieldSelection tree,
  FieldSelection selection,
  List<String> path,
) {
  if (selection.isEmpty) {
    throw SelectionException(
      path,
      reason: path.isEmpty
          ? 'the selection names no field; leave it out to select every field'
          : 'this field is an object: name the fields to select beneath it',
    );
  }
  for (final name in selection.keys) {
    if (!tree.containsKey(name)) {
      final names = tree.keys.map((field) => '`$field`').join(', ');
      throw SelectionException([
        ...path,
        name,
      ], reason: 'no such field; the fields here are $names');
    }
  }
  final narrowed = <String, Object?>{};
  for (final MapEntry(key: name, value: beneath) in tree.entries) {
    if (!selection.containsKey(name)) continue;
    final chosen = selection[name];
    final at = [...path, name];
    switch ((beneath, chosen)) {
      case (
        final Map<String, Object?> fields,
        final Map<String, Object?> picked,
      ):
        narrowed[name] = _narrow(fields, picked, at);
      case (final Map<String, Object?> fields, true):
        // An object selected whole is selected with its whole subtree.
        narrowed[name] = fields;
      case (Map<String, Object?>(), _):
        throw SelectionException(
          at,
          reason:
              'this field is an object: select it with `true`, or name the fields to select beneath '
              'it',
        );
      case (_, Map<String, Object?>()):
        throw SelectionException(
          at,
          reason:
              'this field has no fields beneath it: select it without a block',
        );
      case (_, true):
        narrowed[name] = true;
      default:
        throw SelectionException(
          at,
          reason:
              'a field is selected with `true`, or with the fields beneath it',
        );
    }
  }
  return narrowed;
}
