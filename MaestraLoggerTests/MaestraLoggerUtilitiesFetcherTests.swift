//
//  MaestraLoggerUtilitiesFetcherTests.swift
//  MaestraLoggerTests
//
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
import Foundation
@testable import MaestraLogger

@Suite("MaestraLoggerUtilitiesFetcher App Group resolution")
struct MaestraLoggerUtilitiesFetcherTests {

    @Test
    func resolvesWithoutTrapping() {
        let id = MaestraLoggerUtilitiesFetcher().applicationGroupIdentifier
        if let id {
            #expect(id.hasPrefix(AppGroupResolver.prefix) || AppGroupResolver.isLegacy(id))
        }
    }
}
