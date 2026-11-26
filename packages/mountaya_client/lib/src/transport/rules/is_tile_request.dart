/// Returns whether [url] is a request to the Tile API that [tiles] reaches: an `http` or `https`
/// address of the same origin, its scheme and host read without regard to case and its port with
/// the scheme's default filled in, naming no user and no password, whose path, its dot segments
/// resolved, is the base address's own path or lies under it at a segment boundary.
///
/// So under the default base, `https://tiles.mountaya.com/v1/zones/12/2093/1425` is one, and
/// `https://tiles.mountaya.com.example.net/v1/zones` is not. It is how a map's own requests are
/// given a credential for the Tile API and for no other host a style names.
bool isTileRequest(Uri url, Uri tiles) {
  final scheme = url.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return false;
  if (tiles.scheme.toLowerCase() != scheme) return false;
  if (url.userInfo.isNotEmpty || url.host.isEmpty) return false;
  if (url.host.toLowerCase() != tiles.host.toLowerCase()) return false;
  if (url.port != tiles.port) return false;
  final path = url.normalizePath().path;
  var base = tiles.normalizePath().path;
  while (base.endsWith('/')) {
    base = base.substring(0, base.length - 1);
  }
  return base.isEmpty || path == base || path.startsWith('$base/');
}
