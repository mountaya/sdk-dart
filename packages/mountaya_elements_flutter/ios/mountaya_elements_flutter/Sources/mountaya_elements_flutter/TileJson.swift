import Foundation

/// TileJson reads the credit a TileJSON states from an answer MapLibre's request hook heard: an
/// answer of 200 to 299 whose body, read up to `maxBytes` where its type names JSON or it opens with
/// `{`, is a JSON object naming its `tilejson` version and a non-empty string `attribution`.
enum TileJson {
  /// maxBytes is the most of a body read for the TileJSON it may hold: a TileJSON is small, and a
  /// larger body is none.
  static let maxBytes = 256 * 1024

  /// attribution answers the credit `data`, an answer's body of the type `type` names, states where
  /// it is a TileJSON, or nil.
  static func attribution(of data: Data?, type: String?) -> String? {
    guard let data, !data.isEmpty, data.count <= maxBytes else { return nil }
    let isJson = type?.lowercased().contains("json") ?? false
    guard isJson || data.first == UInt8(ascii: "{") else { return nil }
    guard
      let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      object["tilejson"] != nil,
      let attribution = object["attribution"] as? String,
      !attribution.isEmpty
    else { return nil }
    return attribution
  }
}
