import '../contracts/camera_pose.dart';

/// Whether a recording that captures [captured] captures exactly the
/// viewports its sweep jumped through, [swept], so the recorder needs no warm
/// pass of its own (`geo.camera.swept-viewports`).
///
/// It does where both hold the same number of frames and each frame of one is
/// the same pose as the frame of the other at its index, every field compared
/// exactly, as [CameraPose] compares: a clearance pass that lowered one
/// frame's pitch or zoom shows ground the sweep never framed. Two sweeps of no
/// frame capture each other.
bool capturesSweptViewports(List<CameraPose> swept, List<CameraPose> captured) {
  if (swept.length != captured.length) return false;
  for (var index = 0; index < swept.length; index++) {
    if (swept[index] != captured[index]) return false;
  }
  return true;
}
