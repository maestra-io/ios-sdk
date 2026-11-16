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
    func promotionTypeReadsOnlyTheRenamedValue() throws {
        let json = Data("[\"internal\", \"external\", \"mindbox\"]".utf8)
        let decoded = try JSONDecoder().decode([PromotionTypeResponse].self, from: json)
        #expect(decoded == [.internal, .external, .unknown])
        #expect(PromotionTypeResponse.internal.rawValue == "internal")
    }

    @Test
    func unknownProcessingStatusDecodesAsUnknown() throws {
        let json = Data("[\"MindboxServerError\"]".utf8)
        #expect(try JSONDecoder().decode([ProcessingStatusResponse].self, from: json) == [.unknown])
    }
}
