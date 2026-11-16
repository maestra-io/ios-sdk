//
//  WireProtocolTests.swift
//  MaestraLoggerTests
//
//  Pins the literal values in LegacyKeys.swift. These strings go over the wire or name data that
//  older SDK versions left on the device; a failure here means a protocol or storage break.
//

import Testing
@_spi(Internal) @testable import MaestraLogger

@Suite("WireProtocol & LegacyKeys literals")
struct WireProtocolTests {

    @Test("Wire constants keep their pre-rename values")
    func wireValues() {
        #expect(WireProtocol.platformIdKey == "mindboxId")
    }

    @Test("Legacy on-device names keep their pre-rename values")
    func legacyValues() {
        #expect(LegacyKeys.appGroupPrefix == "group.cloud.Mindbox.")
        #expect(LegacyKeys.webViewLocalStateSuiteName == "cloud.Mindbox.webview.localState")
        #expect(LegacyKeys.webViewHTMLCacheDirectory == "cloud.Mindbox.InAppWebViewHTML")
    }
}
