//
//  WireProtocolTests.swift
//  MaestraLoggerTests
//
//  Pins the literal values in WireProtocol.swift. These strings go over the wire;
//  a failure here means a protocol break.
//

import Testing
@_spi(Internal) @testable import MaestraLogger

@Suite("WireProtocol literals")
struct WireProtocolTests {

    @Test("Wire constants match the API contract")
    func wireValues() {
        #expect(WireProtocol.customerIdKey == "customerId")
    }
}
