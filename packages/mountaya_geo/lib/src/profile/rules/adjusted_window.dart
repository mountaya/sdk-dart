import '../contracts/profile_range.dart';
import 'clamp_range.dart';

/// The step an assistive technology's adjustment moves an end of a profile
/// navigator's window by, a twentieth of the itinerary of [totalDistance].
double navigatorStep(double totalDistance) => totalDistance / 20;

/// The window an adjustment of [byMeters] leaves, moving the start of
/// [window] where [isStart] and its end otherwise, held by [clampRange] to the
/// itinerary of [totalDistance].
ProfileRange adjustedWindow(
  ProfileRange window, {
  required bool isStart,
  required double byMeters,
  required double totalDistance,
}) => clampRange(
  isStart
      ? ProfileRange(from: window.from + byMeters, to: window.to)
      : ProfileRange(from: window.from, to: window.to + byMeters),
  totalDistance,
);
