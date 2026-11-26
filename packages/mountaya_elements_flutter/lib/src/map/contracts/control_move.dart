/// How a map control moves the camera (`map.camera.control-moves`), carrying
/// the contract's spelling.
enum ControlMove {
  /// A step of the camera one zoom in.
  zoomIn('zoom-in'),

  /// A step of the camera one zoom out.
  zoomOut('zoom-out'),

  /// A turn of the bearing and the pitch to 0.
  resetNorth('reset-north');

  const ControlMove(this.id);

  /// The move as the contract spells it.
  final String id;
}
