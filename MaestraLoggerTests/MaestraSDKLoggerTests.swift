//
//  MaestraSDKLoggerTests.swift
//  MaestraLoggerTests
//
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
import Foundation
@testable import MaestraLogger

// `MaestraSDKLogger.shared.logLevel` is process-global and unsynchronized: read it, never set it; suites run in parallel.
@Suite("MaestraSDKLogger singleton", .tags(.loggingAPI))
struct MaestraSDKLoggerTests {

    @Test("Internal log at/above threshold runs the full write path without trapping")
    func internalLogAtThresholdDoesNotTrap() {
        let level = MaestraSDKLogger.shared.logLevel
        MaestraSDKLogger.shared.log(level: level, message: "passes threshold",
                            date: Date(), category: .general, subsystem: "io.maestra")
    }

    @Test("Internal log below threshold short-circuits without trapping")
    func internalLogBelowThresholdDoesNotTrap() {
        let level = MaestraSDKLogger.shared.logLevel
        guard level > .debug else { return }
        MaestraSDKLogger.shared.log(level: .debug, message: "below threshold",
                            date: Date(), category: .general, subsystem: "io.maestra")
    }

    @Test("Public log entry point runs without trapping")
    func publicLogDoesNotTrap() {
        MaestraSDKLogger.shared.log(level: .debug, message: "public entry point")
    }
}
