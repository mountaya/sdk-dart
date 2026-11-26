import 'package:meta/meta.dart';

import '../contracts/camera_motion.dart';
import '../contracts/camera_target.dart';

/// A camera move the engine handed a `ScriptedMapSurface`: the members it
/// states, and how it moves.
@immutable
final class ScriptedMove {
  /// The move to [target] by [motion].
  const ScriptedMove({required this.target, required this.motion});

  /// The members the move states.
  final CameraTarget target;

  /// How the camera moves there.
  final CameraMotion motion;

  @override
  bool operator ==(Object other) =>
      other is ScriptedMove && other.target == target && other.motion == motion;

  @override
  int get hashCode => Object.hash(target, motion);

  @override
  String toString() => 'ScriptedMove($target, $motion)';
}
