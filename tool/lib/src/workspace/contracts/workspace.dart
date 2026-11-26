import 'package:path/path.dart' as p;

/// One member of the pub workspace, as the root `pubspec.yaml` lists it under `workspace:`.
final class WorkspaceMember {
  /// A member as its own `pubspec.yaml` declares it.
  const WorkspaceMember({
    required this.name,
    required this.directory,
    required this.relativePath,
    required this.usesFlutter,
    required this.dependencies,
    required this.devDependencies,
    required this.isPublished,
  });

  /// The package's name, from its `pubspec.yaml`.
  final String name;

  /// The member's directory, absolute.
  final String directory;

  /// The member's directory as the root's `workspace:` lists it, in POSIX form.
  final String relativePath;

  /// Whether the member depends on the Flutter SDK, which decides the runner its suite takes.
  final bool usesFlutter;

  /// The names under `dependencies:`.
  final Set<String> dependencies;

  /// The names under `dev_dependencies:`.
  final Set<String> devDependencies;

  /// Whether the member is published, which every member under `packages/` is and the private
  /// tool packages are not (`publish_to: none`).
  final bool isPublished;

  /// The path of [relative] inside the member, absolute.
  String resolve(String relative) => p.join(directory, relative);

  @override
  String toString() => name;
}

/// The pub workspace: the repository's root and the members its `pubspec.yaml` lists.
final class Workspace {
  /// A workspace rooted at [root].
  const Workspace({required this.root, required this.members});

  /// The repository's root, absolute: the directory whose `pubspec.yaml` declares `workspace:`.
  final String root;

  /// Every member, in the order the root lists them.
  final List<WorkspaceMember> members;

  /// The published packages, the members under `packages/`.
  Iterable<WorkspaceMember> get packages =>
      members.where((member) => member.isPublished);

  /// The member named [name], or `null` where the workspace holds none.
  WorkspaceMember? member(String name) {
    for (final member in members) {
      if (member.name == name) return member;
    }
    return null;
  }

  /// The path of [absolute] relative to the root, in POSIX form, as every gate prints it.
  String relative(String absolute) =>
      p.posix.joinAll(p.split(p.relative(absolute, from: root)));
}
