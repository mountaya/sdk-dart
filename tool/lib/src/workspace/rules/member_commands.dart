import 'dart:io';

import 'package:path/path.dart' as p;

import '../contracts/workspace.dart';

/// A step `tool/workspace.dart` runs in each member.
enum WorkspaceStep {
  /// The analyzer over the member, infos included.
  analyze,

  /// The member's whole suite.
  test,

  /// The member's conformance runners alone, under `test/conformance/`.
  conformance,

  /// `pub publish --dry-run`, for a published package.
  publish,
}

/// One command run in one member, or the reason it is not run there.
final class MemberCommand {
  /// A command [executable] with [arguments], run in [member]'s directory.
  const MemberCommand(this.member, this.executable, this.arguments)
    : skipped = null;

  /// No command: [skipped] says why the step does not apply to [member].
  const MemberCommand.skip(this.member, String this.skipped)
    : executable = '',
      arguments = const [];

  /// The member the command runs in.
  final WorkspaceMember member;

  /// `dart` or `flutter`.
  final String executable;

  /// The command's arguments.
  final List<String> arguments;

  /// Why the step is not run in this member, or `null` where it is.
  final String? skipped;

  /// The command as a person would type it.
  String get display => [executable, ...arguments].join(' ');
}

/// Returns the command [step] runs in [member]: `dart` for a pure member and `flutter` for one
/// that depends on Flutter, since only Flutter's runner loads `dart:ui` (SPEC.md section 2).
MemberCommand memberCommand(WorkspaceMember member, WorkspaceStep step) {
  final runner = member.usesFlutter ? 'flutter' : 'dart';
  final hasTests = Directory(member.resolve('test')).existsSync();
  switch (step) {
    case WorkspaceStep.analyze:
      return MemberCommand(member, runner, const ['analyze', '--fatal-infos']);
    case WorkspaceStep.test:
      if (!hasTests) {
        return MemberCommand.skip(member, 'it has no test/ directory');
      }
      return MemberCommand(member, runner, const ['test']);
    case WorkspaceStep.conformance:
      if (!Directory(member.resolve(p.join('test', 'conformance')))
          .existsSync()) {
        return MemberCommand.skip(
          member,
          'it has no test/conformance/ directory',
        );
      }
      return MemberCommand(member, runner, const ['test', 'test/conformance']);
    case WorkspaceStep.publish:
      if (!member.isPublished) {
        return MemberCommand.skip(
          member,
          'it is never published (publish_to: none)',
        );
      }
      return MemberCommand(member, runner, const [
        'pub',
        'publish',
        '--dry-run',
      ]);
  }
}

/// Whether every warning `pub publish --dry-run` printed in [output] is pub's warning on an exact
/// pin between the five packages, which SPEC.md section 10 asks for: such a run passes, where pub
/// exits 65 on any warning.
bool warnsOnExactPinsAlone(String output) {
  final count = RegExp(
    r'^Package has (\d+) warnings?\.$',
    multiLine: true,
  ).firstMatch(output);
  if (count == null) return false;
  final pins = RegExp(
    r'^\* Your dependency on "mountaya_[a-z_]+" should allow more than one version',
    multiLine: true,
  ).allMatches(output).length;
  return pins > 0 && pins == int.parse(count[1] ?? '0');
}
