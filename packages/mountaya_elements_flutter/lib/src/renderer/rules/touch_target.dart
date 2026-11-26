import 'package:flutter/foundation.dart';

/// The side of the touch target [platform]'s guidelines name, in logical pixels: 44 points on iOS
/// and macOS, as Apple's Human Interface Guidelines name it, and 48 density-independent pixels
/// everywhere else, as Android's accessibility guidelines name it.
///
/// It is the side of every control's button and the least height of every row and box a reader
/// presses, and the least side of the hit area around a chip drawn smaller, as `sdk-swift` sizes
/// its controls at 44 points and `sdk-kotlin` at 48 density-independent pixels.
double touchTarget(TargetPlatform platform) => switch (platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => 44,
  _ => 48,
};
