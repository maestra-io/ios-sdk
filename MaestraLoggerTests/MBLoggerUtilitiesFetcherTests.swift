//
//  MBLoggerUtilitiesFetcherTests.swift
//  MaestraLoggerTests
//
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
import Foundation
@testable import MaestraLogger

@Suite("MBLoggerUtilitiesFetcher App Group resolution")
struct MBLoggerUtilitiesFetcherTests {

    @Test
    func resolvesWithoutTrapping() {
        let id = MBLoggerUtilitiesFetcher().applicationGroupIdentifier
        if let id {
            #expect(id.hasPrefix(AppGroupResolver.prefix) || AppGroupResolver.isLegacy(id))
        }
    }
}
