/// What an instruction's copy key may take besides itself: the way's name,
/// and a roundabout's exit (`geo.navigation.instruction-keys`).
///
/// A host's strings put each where their language's grammar does. The values
/// are declared in the order of their ids.
enum NavigationInstructionArgument {
  /// The roundabout exit to take, from 1.
  exit('exit'),

  /// The name of the way the step follows.
  name('name');

  const NavigationInstructionArgument(this.id);

  /// The argument's id, as the contract names it in a key's arguments.
  final String id;
}
