import 'package:meta/meta.dart';

import 'layers_panel_choice.dart';

/// What a press on a row of a layers picker asks for
/// (`geo.layers.picker-rows`): the command of the row's choice with the row's
/// slug, which the layers selection carries out, or, for a row showing its
/// lock, the report that the entry was pressed, which selects nothing.
///
/// It is one of two: a command, whose [choice] is stated, or a report of a
/// locked entry, whose [choice] is `null` and [isLocked] true.
///
/// Two are equal where they are of one kind and hold the same.
@immutable
final class LayersPanelPress {
  /// The selection's command for [choice], with the entry's [slug].
  const LayersPanelPress.command({
    required LayersPanelChoice this.choice,
    required this.slug,
  });

  /// The report that the entry [slug] names, out of the viewer's reach, was
  /// pressed.
  const LayersPanelPress.locked(this.slug) : choice = null;

  /// The choice whose command the press asks for, or `null` where the press
  /// reports a locked entry.
  final LayersPanelChoice? choice;

  /// The entry's slug.
  final String slug;

  /// Whether the press reports an entry out of the viewer's reach, which
  /// selects nothing.
  bool get isLocked => choice == null;

  @override
  bool operator ==(Object other) =>
      other is LayersPanelPress && other.choice == choice && other.slug == slug;

  @override
  int get hashCode => Object.hash(choice, slug);

  @override
  String toString() => switch (choice) {
    final choice? => 'LayersPanelPress.command(${choice.id}, $slug)',
    null => 'LayersPanelPress.locked($slug)',
  };
}
