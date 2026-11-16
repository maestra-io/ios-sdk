//
//  LegacyKeys.swift
//  MaestraLogger
//
//  The only place in the SDK sources that keeps the pre-rename brand name.
//  Do not move these strings elsewhere and do not rename them: they name on-device data
//  left by earlier versions and fields of the API contract.
//
//  Both enums are SPI: the Maestra module and the test targets reach them with
//  `@_spi(Internal) import MaestraLogger`, while a plain `import MaestraLogger` from a host app
//  does not see them, so they never become part of the public SDK surface.
//

import Foundation

/// On-device names written by SDK versions before the rename.
/// Kept so that an in-place upgrade finds the data it left behind.
@_spi(Internal) public enum LegacyKeys {

    /// App Group id prefix used before the rename (`group.cloud.Mindbox.<bundleId>`).
    /// The SDK still opens this group when the host app has not switched its entitlements yet
    /// and copies its data into the new group when both are present.
    public static let appGroupPrefix = "group.cloud.Mindbox."

    /// UserDefaults suite that holds the in-app WebView `localState` values.
    public static let webViewLocalStateSuiteName = "cloud.Mindbox.webview.localState"

    /// Caches sub-directory of the in-app WebView HTML URLCache.
    public static let webViewHTMLCacheDirectory = "cloud.Mindbox.InAppWebViewHTML"
}

/// Keys of the API request/response bodies. Changing any of them is an API change, not a rename.
@_spi(Internal) public enum WireProtocol {

    /// Customer id key inside `ids` that the API reads and returns.
    public static let platformIdKey = "mindboxId"
}
