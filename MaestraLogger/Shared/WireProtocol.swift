//
//  WireProtocol.swift
//  MaestraLogger
//
//  SPI like `LegacyKeys`: the Maestra module and the test targets reach it with
//  `@_spi(Internal) import MaestraLogger`; a host app's plain `import MaestraLogger` does not see it.
//

import Foundation

/// Keys of the API request/response bodies. Changing any of them is an API change, not a rename.
@_spi(Internal) public enum WireProtocol {

    /// Customer id key inside `ids` that the API reads and returns.
    public static let customerIdKey = "customerId"
}
