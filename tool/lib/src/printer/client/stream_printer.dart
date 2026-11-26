import '../model/operation.dart';
import '../model/schema.dart';
import '../model/type_node.dart';
import '../model/unit.dart';
import '../text/code.dart';
import '../text/dart_text.dart';
import 'printed_files.dart';
import 'space.dart';

/// Prints `lib/src/generated/streams.dart`: the union each stream the [surfaces]' operations open
/// reads its events as, by the operation, and the members of each such union, each by the value
/// its discriminator names it with, in the contract's order.
///
/// A stream's reader hands every member this build prints to its reader as an ordinary event
/// unless `sdk/SPEC.md` section 12 names its part, so the members are printed from the model
/// rather than kept by hand: a member a later tag adds is read the day the surface is printed
/// again. An operation whose events are no union of its surface is left out, and read as a stream
/// of no union the client knows. Nothing the client's barrel exports reaches the file, which the
/// transport's stream reading imports alone.
void printStreams(
  PrintedFiles files,
  List<({List<Operation> operations, Space space})> surfaces,
) {
  final file = files.open(Unit.core.at('lib/src/generated/streams.dart'));
  final w = file.writer;
  final c = file.core;
  final unions = <String, String>{};
  final members = <String, List<String>>{};
  for (final (:operations, :space) in surfaces) {
    for (final operation in operations) {
      if (operation.success case EventStreamSuccess(
        event: RefNode(:final name),
      )) {
        if (space.schemas[name] case final UnionSchema union) {
          file.import(space.fileOf(name), names: [name]);
          unions[operation.operationId] = name;
          members[name] ??= [for (final member in union.members) member.value];
        }
      }
    }
  }
  w.doc(
    'The union each stream this build prints reads its events as, by the operation that opens '
    'it, in the model\'s order.',
  );
  w.assignment(
    'const ${c('Map')}<${c('String')}, ${c('Type')}> streamEventUnions',
    Collection.braces([
      for (final MapEntry(key: operation, value: union) in unions.entries)
        Named(DartText.literal(operation), Atom(union)),
    ]),
  );
  w.line();
  w.doc(
    'The members of each union [streamEventUnions] names, each by the value its discriminator '
    'names it with, in the contract\'s order: every member this build prints, which a stream\'s '
    'reader hands on as an ordinary event unless `sdk/SPEC.md` section 12 names its part.',
  );
  w.assignment(
    'const ${c('Map')}<${c('Type')}, ${c('Set')}<${c('String')}>> streamEventMembers',
    Collection.braces([
      for (final MapEntry(key: union, value: values) in members.entries)
        Named(
          union,
          Collection.braces([
            for (final value in values) Atom(DartText.literal(value)),
          ]),
        ),
    ]),
  );
  files.emit(file);
}
