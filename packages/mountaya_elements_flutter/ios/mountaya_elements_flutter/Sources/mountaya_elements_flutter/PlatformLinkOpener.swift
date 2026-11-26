import Foundation
import UIKit

/// PlatformLinkOpener opens an address in the app the device opens that kind of address in, as the
/// native SDKs' elements open a credit's link. It reads the platform and decides nothing: Dart has
/// read the address and chosen to open it.
///
/// It answers whether an app took the address: none does where the address names nothing the
/// system can read, or no app opens it. It is asked on the main thread, where Flutter hands every
/// message and the system opens an address.
final class PlatformLinkOpener: LinkHostApi {
  func openUrl(url: String, completion: @escaping (Result<Bool, Error>) -> Void) {
    guard let address = URL(string: url) else {
      completion(.success(false))
      return
    }
    UIApplication.shared.open(address, options: [:]) { opened in
      completion(.success(opened))
    }
  }
}
