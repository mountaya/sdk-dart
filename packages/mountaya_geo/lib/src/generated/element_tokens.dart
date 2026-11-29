// GENERATED FILE. DO NOT EDIT.
//
// Printed by `mise run generate` from `sdk/elements/tokens.json` of
// mountaya/schemas, model digest
// d6360371707850f03fb8482e01b3f361117a4e4785406d48a35a5c39cc6ce1eb.
// A value that is wrong here is a defect in the contract's table, fixed
// there and printed again, and the next print overwrites any edit
// (SPEC.md section 3).

import '../style/contracts/hex_color.dart';
import '../style/contracts/theme_token.dart';

/// Every colour, shadow and dash the elements are drawn with, as the contract's
/// tokens table names them, each spelled in lower camel case: `control-bg` is
/// `controlBg`. The sizes, the radii, the fonts and the geometry of the shadows
/// are each platform's own and are not here.
///
/// A consumer restyles the elements by copying [standard], every token as the
/// table states it, with the tokens it changes through [copyWith]. Its
/// constructor is private, so a token the contract adds breaks no caller. Two
/// are equal where every token is.
final class ElementTokens {
  const ElementTokens._({
    required this.accent,
    required this.controlBg,
    required this.controlBgHover,
    required this.controlFg,
    required this.controlFgDisabled,
    required this.dimmed,
    required this.focusRing,
    required this.panelBg,
    required this.panelBorder,
    required this.panelFg,
    required this.profileCursor,
    required this.profileGridColor,
    required this.profileLitFill,
    required this.profileNavigatorHandle,
    required this.profileNavigatorVeil,
    required this.profileTooltipBg,
    required this.profileTooltipFg,
    required this.profileWaypointColor,
    required this.profileWaypointLine,
    required this.tableBorder,
    required this.tableRowHover,
    required this.tableSparkBase,
    required this.tooltipBg,
    required this.tooltipFg,
    required this.waypointCardMarkColor,
    required this.waypointCardMarkFg,
    required this.controlShadow,
    required this.profileTooltipShadow,
    required this.profileCursorDash,
  });

  /// Every token as the contract's tokens table states it.
  static const ElementTokens standard = ElementTokens._(
    accent: ThemeToken(light: HexColor(hex: '#1c7ed6')),
    controlBg: ThemeToken(
      light: HexColor(hex: '#ffffff'),
      dark: HexColor(hex: '#25262b'),
    ),
    controlBgHover: ThemeToken(
      light: HexColor(hex: '#f1f3f5'),
      dark: HexColor(hex: '#373a40'),
    ),
    controlFg: ThemeToken(
      light: HexColor(hex: '#212529'),
      dark: HexColor(hex: '#c1c2c5'),
    ),
    controlFgDisabled: ThemeToken(
      light: HexColor(hex: '#adb5bd'),
      dark: HexColor(hex: '#5c5f66'),
    ),
    dimmed: ThemeToken(light: HexColor(hex: '#868e96')),
    focusRing: ThemeToken(light: HexColor(hex: '#1c7ed6')),
    panelBg: ThemeToken(
      light: HexColor(hex: '#ffffff'),
      dark: HexColor(hex: '#25262b'),
    ),
    panelBorder: ThemeToken(
      light: HexColor(hex: '#dee2e6'),
      dark: HexColor(hex: '#373a40'),
    ),
    panelFg: ThemeToken(
      light: HexColor(hex: '#212529'),
      dark: HexColor(hex: '#c1c2c5'),
    ),
    profileCursor: ThemeToken(
      light: HexColor(hex: '#212529'),
      dark: HexColor(hex: '#c1c2c5'),
    ),
    profileGridColor: ThemeToken(
      light: HexColor(hex: '#dee2e6'),
      dark: HexColor(hex: '#373a40'),
    ),
    profileLitFill: ThemeToken(light: HexColor(hex: '#e9501e', opacity: 0.12)),
    profileNavigatorHandle: ThemeToken(
      light: HexColor(hex: '#212529'),
      dark: HexColor(hex: '#c1c2c5'),
    ),
    profileNavigatorVeil: ThemeToken(
      light: HexColor(hex: '#ffffff', opacity: 0.62),
      dark: HexColor(hex: '#000000', opacity: 0.55),
    ),
    profileTooltipBg: ThemeToken(
      light: HexColor(hex: '#ffffff'),
      dark: HexColor(hex: '#2c2e33'),
    ),
    profileTooltipFg: ThemeToken(
      light: HexColor(hex: '#212529'),
      dark: HexColor(hex: '#c1c2c5'),
    ),
    profileWaypointColor: ThemeToken(light: HexColor(hex: '#868e96')),
    profileWaypointLine: ThemeToken(
      light: HexColor(hex: '#adb5bd'),
      dark: HexColor(hex: '#5c5f66'),
    ),
    tableBorder: ThemeToken(
      light: HexColor(hex: '#dee2e6'),
      dark: HexColor(hex: '#373a40'),
    ),
    tableRowHover: ThemeToken(
      light: HexColor(hex: '#f1f3f5'),
      dark: HexColor(hex: '#2c2e33'),
    ),
    tableSparkBase: ThemeToken(
      light: HexColor(hex: '#dee2e6'),
      dark: HexColor(hex: '#373a40'),
    ),
    tooltipBg: ThemeToken(
      light: HexColor(hex: '#212529'),
      dark: HexColor(hex: '#f1f3f5'),
    ),
    tooltipFg: ThemeToken(
      light: HexColor(hex: '#ffffff'),
      dark: HexColor(hex: '#141517'),
    ),
    waypointCardMarkColor: ThemeToken(light: HexColor(hex: '#3b82f6')),
    waypointCardMarkFg: ThemeToken(light: HexColor(hex: '#ffffff')),
    controlShadow: ThemeToken(
      light: [
        HexColor(hex: '#000000', opacity: 0.05),
        HexColor(hex: '#000000', opacity: 0.1),
      ],
    ),
    profileTooltipShadow: ThemeToken(
      light: [HexColor(hex: '#000000', opacity: 0.12)],
    ),
    profileCursorDash: ThemeToken(light: [3, 3]),
  );

  /// The name the tokens table gives each colour token, in its order.
  static const List<String> colorNames = [
    'accent',
    'control-bg',
    'control-bg-hover',
    'control-fg',
    'control-fg-disabled',
    'dimmed',
    'focus-ring',
    'panel-bg',
    'panel-border',
    'panel-fg',
    'profile-cursor',
    'profile-grid-color',
    'profile-lit-fill',
    'profile-navigator-handle',
    'profile-navigator-veil',
    'profile-tooltip-bg',
    'profile-tooltip-fg',
    'profile-waypoint-color',
    'profile-waypoint-line',
    'table-border',
    'table-row-hover',
    'table-spark-base',
    'tooltip-bg',
    'tooltip-fg',
    'waypoint-card-mark-color',
    'waypoint-card-mark-fg',
  ];

  /// The name the tokens table gives each shadow token, in its order.
  static const List<String> shadowNames = [
    'control-shadow',
    'profile-tooltip-shadow',
  ];

  /// The name the tokens table gives each dash token, in its order.
  static const List<String> dashNames = ['profile-cursor-dash'];

  /// The colour token `accent`.
  final ThemeToken<HexColor> accent;

  /// The colour token `control-bg`.
  final ThemeToken<HexColor> controlBg;

  /// The colour token `control-bg-hover`.
  final ThemeToken<HexColor> controlBgHover;

  /// The colour token `control-fg`.
  final ThemeToken<HexColor> controlFg;

  /// The colour token `control-fg-disabled`.
  final ThemeToken<HexColor> controlFgDisabled;

  /// The colour token `dimmed`.
  final ThemeToken<HexColor> dimmed;

  /// The colour token `focus-ring`.
  final ThemeToken<HexColor> focusRing;

  /// The colour token `panel-bg`.
  final ThemeToken<HexColor> panelBg;

  /// The colour token `panel-border`.
  final ThemeToken<HexColor> panelBorder;

  /// The colour token `panel-fg`.
  final ThemeToken<HexColor> panelFg;

  /// The colour token `profile-cursor`.
  final ThemeToken<HexColor> profileCursor;

  /// The colour token `profile-grid-color`.
  final ThemeToken<HexColor> profileGridColor;

  /// The colour token `profile-lit-fill`.
  final ThemeToken<HexColor> profileLitFill;

  /// The colour token `profile-navigator-handle`.
  final ThemeToken<HexColor> profileNavigatorHandle;

  /// The colour token `profile-navigator-veil`.
  final ThemeToken<HexColor> profileNavigatorVeil;

  /// The colour token `profile-tooltip-bg`.
  final ThemeToken<HexColor> profileTooltipBg;

  /// The colour token `profile-tooltip-fg`.
  final ThemeToken<HexColor> profileTooltipFg;

  /// The colour token `profile-waypoint-color`.
  final ThemeToken<HexColor> profileWaypointColor;

  /// The colour token `profile-waypoint-line`.
  final ThemeToken<HexColor> profileWaypointLine;

  /// The colour token `table-border`.
  final ThemeToken<HexColor> tableBorder;

  /// The colour token `table-row-hover`.
  final ThemeToken<HexColor> tableRowHover;

  /// The colour token `table-spark-base`.
  final ThemeToken<HexColor> tableSparkBase;

  /// The colour token `tooltip-bg`.
  final ThemeToken<HexColor> tooltipBg;

  /// The colour token `tooltip-fg`.
  final ThemeToken<HexColor> tooltipFg;

  /// The colour token `waypoint-card-mark-color`.
  final ThemeToken<HexColor> waypointCardMarkColor;

  /// The colour token `waypoint-card-mark-fg`.
  final ThemeToken<HexColor> waypointCardMarkFg;

  /// The shadow token `control-shadow`: each layer's colour, in drawing order.
  final ThemeToken<List<HexColor>> controlShadow;

  /// The shadow token `profile-tooltip-shadow`: each layer's colour, in drawing
  /// order.
  final ThemeToken<List<HexColor>> profileTooltipShadow;

  /// The dash token `profile-cursor-dash`: lengths, alternately drawn and
  /// skipped.
  final ThemeToken<List<double>> profileCursorDash;

  /// These tokens with each token given in place of its own, every other kept.
  ElementTokens copyWith({
    ThemeToken<HexColor>? accent,
    ThemeToken<HexColor>? controlBg,
    ThemeToken<HexColor>? controlBgHover,
    ThemeToken<HexColor>? controlFg,
    ThemeToken<HexColor>? controlFgDisabled,
    ThemeToken<HexColor>? dimmed,
    ThemeToken<HexColor>? focusRing,
    ThemeToken<HexColor>? panelBg,
    ThemeToken<HexColor>? panelBorder,
    ThemeToken<HexColor>? panelFg,
    ThemeToken<HexColor>? profileCursor,
    ThemeToken<HexColor>? profileGridColor,
    ThemeToken<HexColor>? profileLitFill,
    ThemeToken<HexColor>? profileNavigatorHandle,
    ThemeToken<HexColor>? profileNavigatorVeil,
    ThemeToken<HexColor>? profileTooltipBg,
    ThemeToken<HexColor>? profileTooltipFg,
    ThemeToken<HexColor>? profileWaypointColor,
    ThemeToken<HexColor>? profileWaypointLine,
    ThemeToken<HexColor>? tableBorder,
    ThemeToken<HexColor>? tableRowHover,
    ThemeToken<HexColor>? tableSparkBase,
    ThemeToken<HexColor>? tooltipBg,
    ThemeToken<HexColor>? tooltipFg,
    ThemeToken<HexColor>? waypointCardMarkColor,
    ThemeToken<HexColor>? waypointCardMarkFg,
    ThemeToken<List<HexColor>>? controlShadow,
    ThemeToken<List<HexColor>>? profileTooltipShadow,
    ThemeToken<List<double>>? profileCursorDash,
  }) => ElementTokens._(
    accent: accent ?? this.accent,
    controlBg: controlBg ?? this.controlBg,
    controlBgHover: controlBgHover ?? this.controlBgHover,
    controlFg: controlFg ?? this.controlFg,
    controlFgDisabled: controlFgDisabled ?? this.controlFgDisabled,
    dimmed: dimmed ?? this.dimmed,
    focusRing: focusRing ?? this.focusRing,
    panelBg: panelBg ?? this.panelBg,
    panelBorder: panelBorder ?? this.panelBorder,
    panelFg: panelFg ?? this.panelFg,
    profileCursor: profileCursor ?? this.profileCursor,
    profileGridColor: profileGridColor ?? this.profileGridColor,
    profileLitFill: profileLitFill ?? this.profileLitFill,
    profileNavigatorHandle:
        profileNavigatorHandle ?? this.profileNavigatorHandle,
    profileNavigatorVeil: profileNavigatorVeil ?? this.profileNavigatorVeil,
    profileTooltipBg: profileTooltipBg ?? this.profileTooltipBg,
    profileTooltipFg: profileTooltipFg ?? this.profileTooltipFg,
    profileWaypointColor: profileWaypointColor ?? this.profileWaypointColor,
    profileWaypointLine: profileWaypointLine ?? this.profileWaypointLine,
    tableBorder: tableBorder ?? this.tableBorder,
    tableRowHover: tableRowHover ?? this.tableRowHover,
    tableSparkBase: tableSparkBase ?? this.tableSparkBase,
    tooltipBg: tooltipBg ?? this.tooltipBg,
    tooltipFg: tooltipFg ?? this.tooltipFg,
    waypointCardMarkColor: waypointCardMarkColor ?? this.waypointCardMarkColor,
    waypointCardMarkFg: waypointCardMarkFg ?? this.waypointCardMarkFg,
    controlShadow: controlShadow ?? this.controlShadow,
    profileTooltipShadow: profileTooltipShadow ?? this.profileTooltipShadow,
    profileCursorDash: profileCursorDash ?? this.profileCursorDash,
  );

  /// The colour token the tokens table names [name], or `null` where it names
  /// no colour.
  ThemeToken<HexColor>? colorNamed(String name) => switch (name) {
    'accent' => accent,
    'control-bg' => controlBg,
    'control-bg-hover' => controlBgHover,
    'control-fg' => controlFg,
    'control-fg-disabled' => controlFgDisabled,
    'dimmed' => dimmed,
    'focus-ring' => focusRing,
    'panel-bg' => panelBg,
    'panel-border' => panelBorder,
    'panel-fg' => panelFg,
    'profile-cursor' => profileCursor,
    'profile-grid-color' => profileGridColor,
    'profile-lit-fill' => profileLitFill,
    'profile-navigator-handle' => profileNavigatorHandle,
    'profile-navigator-veil' => profileNavigatorVeil,
    'profile-tooltip-bg' => profileTooltipBg,
    'profile-tooltip-fg' => profileTooltipFg,
    'profile-waypoint-color' => profileWaypointColor,
    'profile-waypoint-line' => profileWaypointLine,
    'table-border' => tableBorder,
    'table-row-hover' => tableRowHover,
    'table-spark-base' => tableSparkBase,
    'tooltip-bg' => tooltipBg,
    'tooltip-fg' => tooltipFg,
    'waypoint-card-mark-color' => waypointCardMarkColor,
    'waypoint-card-mark-fg' => waypointCardMarkFg,
    _ => null,
  };

  /// The shadow token the tokens table names [name], or `null` where it names
  /// no shadow.
  ThemeToken<List<HexColor>>? shadowNamed(String name) => switch (name) {
    'control-shadow' => controlShadow,
    'profile-tooltip-shadow' => profileTooltipShadow,
    _ => null,
  };

  /// The dash token the tokens table names [name], or `null` where it names no
  /// dash.
  ThemeToken<List<double>>? dashNamed(String name) => switch (name) {
    'profile-cursor-dash' => profileCursorDash,
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ElementTokens &&
          other.accent == accent &&
          other.controlBg == controlBg &&
          other.controlBgHover == controlBgHover &&
          other.controlFg == controlFg &&
          other.controlFgDisabled == controlFgDisabled &&
          other.dimmed == dimmed &&
          other.focusRing == focusRing &&
          other.panelBg == panelBg &&
          other.panelBorder == panelBorder &&
          other.panelFg == panelFg &&
          other.profileCursor == profileCursor &&
          other.profileGridColor == profileGridColor &&
          other.profileLitFill == profileLitFill &&
          other.profileNavigatorHandle == profileNavigatorHandle &&
          other.profileNavigatorVeil == profileNavigatorVeil &&
          other.profileTooltipBg == profileTooltipBg &&
          other.profileTooltipFg == profileTooltipFg &&
          other.profileWaypointColor == profileWaypointColor &&
          other.profileWaypointLine == profileWaypointLine &&
          other.tableBorder == tableBorder &&
          other.tableRowHover == tableRowHover &&
          other.tableSparkBase == tableSparkBase &&
          other.tooltipBg == tooltipBg &&
          other.tooltipFg == tooltipFg &&
          other.waypointCardMarkColor == waypointCardMarkColor &&
          other.waypointCardMarkFg == waypointCardMarkFg &&
          other.controlShadow == controlShadow &&
          other.profileTooltipShadow == profileTooltipShadow &&
          other.profileCursorDash == profileCursorDash);

  @override
  int get hashCode => Object.hashAll([
    accent,
    controlBg,
    controlBgHover,
    controlFg,
    controlFgDisabled,
    dimmed,
    focusRing,
    panelBg,
    panelBorder,
    panelFg,
    profileCursor,
    profileGridColor,
    profileLitFill,
    profileNavigatorHandle,
    profileNavigatorVeil,
    profileTooltipBg,
    profileTooltipFg,
    profileWaypointColor,
    profileWaypointLine,
    tableBorder,
    tableRowHover,
    tableSparkBase,
    tooltipBg,
    tooltipFg,
    waypointCardMarkColor,
    waypointCardMarkFg,
    controlShadow,
    profileTooltipShadow,
    profileCursorDash,
  ]);

  @override
  String toString() =>
      'ElementTokens(accent: $accent, controlBg: $controlBg, controlBgHover: $controlBgHover, controlFg: $controlFg, controlFgDisabled: $controlFgDisabled, dimmed: $dimmed, focusRing: $focusRing, panelBg: $panelBg, panelBorder: $panelBorder, panelFg: $panelFg, profileCursor: $profileCursor, profileGridColor: $profileGridColor, profileLitFill: $profileLitFill, profileNavigatorHandle: $profileNavigatorHandle, profileNavigatorVeil: $profileNavigatorVeil, profileTooltipBg: $profileTooltipBg, profileTooltipFg: $profileTooltipFg, profileWaypointColor: $profileWaypointColor, profileWaypointLine: $profileWaypointLine, tableBorder: $tableBorder, tableRowHover: $tableRowHover, tableSparkBase: $tableSparkBase, tooltipBg: $tooltipBg, tooltipFg: $tooltipFg, waypointCardMarkColor: $waypointCardMarkColor, waypointCardMarkFg: $waypointCardMarkFg, controlShadow: $controlShadow, profileTooltipShadow: $profileTooltipShadow, profileCursorDash: $profileCursorDash)';
}
