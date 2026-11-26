import 'package:meta/meta.dart';

import 'camera_motion_kind.dart';

/// How a renderer moves the camera to a target: at once, along a straight ease,
/// or along the curved flight that pulls out and back in.
///
/// Where the camera lands is the contract's; how it travels there, and for how
/// long, is the platform's.
///
/// Two are equal where they are of one kind over one duration.
@immutable
final class CameraMotion {
  const CameraMotion._(this.kind, this.duration);

  /// An ease over [duration], or over the renderer's own duration where it is
  /// `null`.
  const CameraMotion.ease([Duration? duration])
    : this._(CameraMotionKind.ease, duration);

  /// A move at once.
  static const CameraMotion jump = CameraMotion._(CameraMotionKind.jump, null);

  /// A curved flight over the renderer's own duration.
  static const CameraMotion fly = CameraMotion._(CameraMotionKind.fly, null);

  /// How the camera travels.
  final CameraMotionKind kind;

  /// How long an ease takes, or `null` for the renderer's own duration.
  final Duration? duration;

  @override
  bool operator ==(Object other) =>
      other is CameraMotion && other.kind == kind && other.duration == duration;

  @override
  int get hashCode => Object.hash(kind, duration);

  @override
  String toString() => switch (kind) {
    CameraMotionKind.ease => 'CameraMotion.ease($duration)',
    _ => 'CameraMotion.${kind.name}',
  };
}
