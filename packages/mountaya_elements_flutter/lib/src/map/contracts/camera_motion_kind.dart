/// How a renderer carries the camera to a target.
enum CameraMotionKind {
  /// A motion that lands at once.
  jump,

  /// A motion along a straight ease.
  ease,

  /// A motion along the curved flight that pulls out and back in.
  fly,
}
