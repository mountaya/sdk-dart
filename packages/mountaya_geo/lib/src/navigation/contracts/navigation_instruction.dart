import 'package:meta/meta.dart';

import 'navigation_instruction_key.dart';

/// The copy key a step's instruction is said with and the arguments the key
/// takes, never the sentence (`geo.navigation.instruction-keys`).
///
/// The words are the host's: its strings hold a sentence for each [key], and
/// a language puts the [name] and the [exit] where its own grammar does, so
/// one step reads alike in every SDK and in every language a host ships.
///
/// [name] is stated exactly where the key's arguments hold
/// `NavigationInstructionArgument.name`, and [exit] exactly where they hold
/// `NavigationInstructionArgument.exit`: `stepInstruction` alone builds one,
/// so the two never disagree with the key. Two are equal where all three
/// members are.
@immutable
final class NavigationInstruction {
  /// The instruction [key] says, with the arguments it takes; built by
  /// `stepInstruction`.
  @internal
  const NavigationInstruction({required this.key, this.name, this.exit});

  /// The copy key the instruction is said with.
  final NavigationInstructionKey key;

  /// The name of the way, where the key takes one, and `null` where it takes
  /// none.
  final String? name;

  /// The roundabout exit to take, from 1, where the key takes one, and `null`
  /// where it takes none.
  final int? exit;

  @override
  bool operator ==(Object other) =>
      other is NavigationInstruction &&
      other.key == key &&
      other.name == name &&
      other.exit == exit;

  @override
  int get hashCode => Object.hash(key, name, exit);

  @override
  String toString() =>
      'NavigationInstruction(${key.id}, name: $name, exit: $exit)';
}
