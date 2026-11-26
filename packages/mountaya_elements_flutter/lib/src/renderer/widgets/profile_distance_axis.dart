import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../engines/text_layout_cache.dart';
import '../rules/token_color.dart';
import 'mountaya_scope.dart';

/// The least height of the row, in logical pixels.
const double _minHeight = 32;

/// The room between the distances and the names under them, in logical pixels.
const double _gap = 3;

/// The row under a profile's chart: the distance its window spans, labelled at the stops of the
/// reader's unit, and under them the names of the places that divide the itinerary, each centred
/// under its place, the first and the last always drawn and a name between them left out where it
/// would crowd its neighbours, as Geo's `cullCrowdedLabels` decides.
///
/// The row is 32 logical pixels high, taller where the reader's text scale lays its two lines out
/// taller, so neither line clips. Each name is measured once per text scale and kept, so a build
/// that draws the same names, a window moved or a rebuild of the profile, lays none out again.
final class ProfileDistanceAxis extends StatefulWidget {
  /// The axis over [window] of an itinerary [totalDistance] meters long, naming [dividers].
  const ProfileDistanceAxis({
    super.key,
    required this.totalDistance,
    required this.window,
    required this.dividers,
    required this.units,
  });

  /// The itinerary's length, in meters.
  final double totalDistance;

  /// The stretch of the itinerary the chart above draws.
  final ProfileRange window;

  /// The places that divide the itinerary, where they stand on the chart.
  final List<CurveDivider> dividers;

  /// The units every distance is written in.
  final UnitPreferences units;

  @override
  State<ProfileDistanceAxis> createState() => _ProfileDistanceAxisState();
}

final class _ProfileDistanceAxisState extends State<ProfileDistanceAxis> {
  final TextLayoutCache _texts = TextLayoutCache();

  @override
  void dispose() {
    _texts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    final base = DefaultTextStyle.of(context).style;
    final caption = base.copyWith(
      fontSize: 10,
      color: tokenColor(tokens.dimmed, scheme),
    );
    final named = base.copyWith(
      fontSize: 10,
      color: tokenColor(tokens.panelFg, scheme),
    );
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    TextPainter laid(String text, TextStyle style) => _texts.layout(
      text,
      style,
      textScaler: scaler,
      textDirection: direction,
    );
    final namesTop = laid('Hg', caption).height + _gap;
    final height = math.max(_minHeight, namesTop + laid('Hg', named).height);
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final window = widget.window;
          final ticks = distanceTicks(
            window.from,
            window.to,
            widget.units.length,
          );
          final labels = [
            for (final divider in widget.dividers)
              if (divider.place.name case final name? when name.isNotEmpty)
                (divider, name, laid(name, named).width),
          ];
          final boxes = [
            for (final (divider, _, textWidth) in labels)
              axisLabelBox(
                divider.key,
                x: divider.x / profileViewBox * width,
                textWidth: textWidth,
                width: width,
              ),
          ];
          final hidden = cullCrowdedLabels(boxes).toSet();
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final tick in ticks)
                Positioned(
                  left:
                      profileX(tick.meters, widget.totalDistance, window) /
                      profileViewBox *
                      width,
                  top: 0,
                  child: FractionalTranslation(
                    translation: const Offset(-0.5, 0),
                    child: Text(
                      formatDistanceTick(tick, widget.units),
                      style: caption,
                    ),
                  ),
                ),
              for (final (index, (divider, name, _)) in labels.indexed)
                if (!hidden.contains(divider.key))
                  Positioned(
                    key: ValueKey(divider.key),
                    left: boxes[index].left,
                    top: namesTop,
                    child: Text(name, style: named, maxLines: 1),
                  ),
            ],
          );
        },
      ),
    );
  }
}
