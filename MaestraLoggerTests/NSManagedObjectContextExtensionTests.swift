//
//  NSManagedObjectContextExtensionTests.swift
//  MaestraLoggerTests
//
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
import Foundation
import CoreData
@testable import MaestraLogger

@Suite("NSManagedObjectContext perform helpers", .tags(.storage))
struct NSManagedObjectContextExtensionTests {

    private struct TestError: Error {}

    private func makeContext() -> NSManagedObjectContext {
        NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    }

    @Test("executePerformAndWait returns the block result")
    func executeReturnsValue() {
        let context = makeContext()
        let result = context.executePerformAndWait { 21 + 21 }
        #expect(result == 42)
    }

    @Test("executePerformAndWait rethrows the block error")
    func executeRethrows() {
        let context = makeContext()
        #expect(throws: TestError.self) {
            try context.executePerformAndWait { throw TestError() }
        }
    }

    @Test("maestraPerformAndWait returns the block result through the helper")
    func maestraReturnsValue() {
        let context = makeContext()
        let result = context.maestraPerformAndWait { "ok" }
        #expect(result == "ok")
    }

    @Test("maestraPerformAndWait rethrows the block error through the rescue path")
    func maestraRethrows() {
        let context = makeContext()
        #expect(throws: TestError.self) {
            try context.maestraPerformAndWait { throw TestError() }
        }
    }
}
