//
//  WireEnumRawValueTests.swift
//  MaestraTests
//

import Testing
import Foundation
@testable import Maestra

@Suite("Response enums keep their backend raw values")
struct WireEnumRawValueTests {

    @Test
    func unknownProcessingStatusDecodesAsUnknown() throws {
        let json = Data("[\"UnknownServerError\"]".utf8)
        #expect(try JSONDecoder().decode([ProcessingStatusResponse].self, from: json) == [.unknown])
    }
}
