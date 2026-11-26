/// The layers catalogue's path on the Tile API, the `manifestPath` the access
/// fixture declares: the catalogue `MapEngine.loadLayers` and
/// `MapEngine.setTerrain` read through the client.
const String layersManifestPath = '/v1/tile-layers';

/// Answers the address the layers catalogue is read at, which a refusal of it
/// is told at (`map.events.access-refused`): the Tile API's address as the
/// client reaches it, [tilesBaseUrl], with the catalogue's path joined on and
/// no slash doubled, every slash ending the address dropped first.
///
/// The read goes through the client, whose refusal carries a status and no
/// address.
String layersManifestAddress(String tilesBaseUrl) {
  var end = tilesBaseUrl.length;
  while (end > 0 && tilesBaseUrl.codeUnitAt(end - 1) == 0x2f) {
    end -= 1;
  }
  return tilesBaseUrl.substring(0, end) + layersManifestPath;
}
