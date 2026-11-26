import 'json_reader.dart';

/// The unit of a client an operation, a template, a component or a webhook event belongs to, as
/// `sdk/model.json` states it on each (`sdk/SPEC.md`, "The three layers, in every language").
///
/// The printer splits the surface by this key and by no list of its own (SPEC.md section 3).
enum Unit {
  /// The core, which every client holds: everything the admin unit does not.
  core,

  /// The admin unit: the operations of the `admin` group, webhook receiving, and the components
  /// only those reach.
  admin;

  /// Reads the `unit` [reader]'s object states, refusing one it names no unit of and one this
  /// printer does not know.
  static Unit read(JsonReader reader) {
    final key = reader.string('unit');
    for (final unit in values) {
      if (unit.name == key) return unit;
    }
    throw reader.refuse(
      'a unit `$key`, which this printer does not know',
      'unit',
    );
  }
}
