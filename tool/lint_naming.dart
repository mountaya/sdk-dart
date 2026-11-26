/// The naming law of SPEC.md section 5, run once at the repository's root as
/// `mise run lint:naming`.
library;

import 'package:mountaya_tool/src/gates/engines/gate_runner.dart';
import 'package:mountaya_tool/src/gates/engines/workspace_analysis.dart';
import 'package:mountaya_tool/src/gates/rules/naming.dart';
import 'package:mountaya_tool/src/gates/rules/published_names.dart';
import 'package:mountaya_tool/src/workspace/contracts/workspace.dart';

const _usage = '''
Checks the naming law of SPEC.md section 5 over every hand-written name the published
packages declare: casing, acronyms as words, the `Mountaya` prefix, `Engine` for a machine,
`Inert` for a null object, no Helper or Util, the closed handler verbs, the accessor's one
subject, the controlled pair, a widget's subject, and no published name shadowing dart:core
or package:flutter/widgets.dart. It prints "N checked, M exempt" and each exemption with its
sentence. Generated names are the contract's and Pigeon's, and are not read.

  dart run tool/lint_naming.dart''';

Future<void> main(List<String> arguments) =>
    runGate(arguments, _usage, (workspace) async {
      final published = {
        for (final member in workspace.packages)
          member.name: PublishedNames.read(member.name, member.directory),
      };
      final names = await _importedBeside(workspace);
      return checkNaming(
        workspace,
        NamingContext(
          published: published,
          flutterWidgetNames: names.widgets,
          coreNames: names.core,
        ),
      );
    });

/// The names a consumer imports beside this SDK: `dart:core`'s, and Flutter's widgets library's
/// as a Flutter member of the workspace resolves it.
Future<({Set<String> core, Set<String> widgets})> _importedBeside(
  Workspace workspace,
) async {
  final flutter = workspace.packages
      .where((member) => member.usesFlutter)
      .firstOrNull;
  final pure = workspace.packages
      .where((member) => !member.usesFlutter)
      .firstOrNull;
  final anchor = flutter ?? pure;
  if (anchor == null) return (core: <String>{}, widgets: <String>{});
  final analysis = WorkspaceAnalysis.open([anchor.directory]);
  try {
    final core = await analysis.exportedNames(anchor.directory, 'dart:core');
    final widgets = flutter == null
        ? <String>{}
        : await analysis.exportedNames(
            flutter.directory,
            'package:flutter/widgets.dart',
          );
    return (core: core, widgets: widgets);
  } finally {
    await analysis.close();
  }
}
