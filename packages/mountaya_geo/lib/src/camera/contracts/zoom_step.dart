/// One of a map's two zoom controls, the step it takes, carrying the
/// contract's spelling (`geo.camera.zoom-limit-reached`).
enum ZoomStep {
  /// The control that steps the camera one zoom in.
  zoomIn('zoom-in'),

  /// The control that steps the camera one zoom out.
  zoomOut('zoom-out');

  const ZoomStep(this.id);

  /// The control as `geo/zoom-limit-reached.json` spells it.
  final String id;
}
