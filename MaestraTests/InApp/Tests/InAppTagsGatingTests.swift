//
//  InAppTagsGatingTests.swift
//  MaestraTests
//
//  Created by Akylbek Utekeshev on 01.07.2026.
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
@testable import Maestra

@Suite("gatedTags pure function tests")
struct InAppTagsGatingTests {

    @Test("Returns tags unchanged when tags are non-empty", .tags(.inAppTags))
    func returnsTagsWhenNonEmpty() {
        let tags: [String: String]? = ["templateType": "Popup"]
        #expect(InAppTagsGating.gatedTags(tags) == tags)
    }

    @Test("Returns nil when tags are nil", .tags(.inAppTags))
    func returnsNilWhenTagsNil() {
        let tags: [String: String]? = nil
        #expect(InAppTagsGating.gatedTags(tags) == nil)
    }

    @Test("Returns nil when tags are empty", .tags(.inAppTags))
    func returnsNilWhenTagsEmpty() {
        let tags: [String: String]? = [:]
        #expect(InAppTagsGating.gatedTags(tags) == nil)
    }
}
