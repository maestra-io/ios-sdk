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
    func promotionTypeReadsLegacyValuesAsInternal() throws {
        let json = Data("[\"internal\", \"mindbox\", \"maestra\", \"external\", \"somethingElse\"]".utf8)
        let decoded = try JSONDecoder().decode([PromotionTypeResponse].self, from: json)
        #expect(decoded == [.internal, .internal, .internal, .external, .unknown])
    }

    @Test
    func promotionTypeWritesInternalWithTheNewValue() throws {
        let encoded = try JSONEncoder().encode([PromotionTypeResponse.internal])
        #expect(String(decoding: encoded, as: UTF8.self) == "[\"internal\"]")
    }

    @Test
    func unknownProcessingStatusDecodesAsUnknown() throws {
        let json = Data("[\"MindboxServerError\"]".utf8)
        #expect(try JSONDecoder().decode([ProcessingStatusResponse].self, from: json) == [.unknown])
    }
}
