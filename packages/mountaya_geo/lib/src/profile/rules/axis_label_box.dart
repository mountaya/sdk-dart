import '../contracts/axis_label_box.dart';

/// The box a place name [textWidth] wide takes under a profile's distance axis
/// [width] wide, the name of the pass [key]: centred under its place at [x],
/// and moved inside the row where it would pass an edge, so a name near either
/// end stays whole.
///
/// The boxes feed `cullCrowdedLabels`.
AxisLabelBox axisLabelBox(
  String key, {
  required double x,
  required double textWidth,
  required double width,
}) {
  final half = textWidth / 2;
  final upper = width - half < half ? half : width - half;
  final centre = x.clamp(half, upper).toDouble();
  return AxisLabelBox(key: key, left: centre - half, right: centre + half);
}
