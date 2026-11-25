//
//  WireProtocolTests.swift
//  MaestraLoggerTests
//
//  Pins the literal values in WireProtocol.swift and LegacyKeys.swift. These strings go over the wire
//  or name data that older SDK versions left on the device; a failure here means a protocol or storage break.
//

import Testing
@_spi(Internal) @testable import MaestraLogger

@Suite("WireProtocol & LegacyKeys literals")
struct WireProtocolTests {

    @Test("Wire constants match the API contract")
    func wireValues() {
        #expect(WireProtocol.customerIdKey == "customerId")
    }

    @Test("Legacy on-device names keep their pre-rename values")
    func legacyValues() {
        #expect(LegacyKeys.appGroupPrefix == "group.cloud.Mindbox.")
        #expect(LegacyKeys.webViewLocalStateSuiteName == "cloud.Mindbox.webview.localState")
        #expect(LegacyKeys.webViewHTMLCacheDirectory == "cloud.Mindbox.InAppWebViewHTML")
    }
}
