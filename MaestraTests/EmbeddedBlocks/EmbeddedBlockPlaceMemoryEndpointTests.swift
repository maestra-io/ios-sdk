//
//  EmbeddedBlockPlaceMemoryEndpointTests.swift
//  MaestraTests
//
//  Created by vailence on 25.09.2026.
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
@testable import Maestra

// MARK: - Embedded block place memory across configurations

@Suite("Embedded block place memory across configurations", .tags(.embeddedBlocks), .serialized)
@MainActor
struct EmbeddedBlockPlaceMemoryEndpointTests {

    private let storage: PersistenceStorage
    private let coreController: CoreController
    private let controllerQueue: DispatchQueue

    init() {
        TestConfiguration.configure()
        storage = DI.injectOrFail(PersistenceStorage.self)
        storage.reset()
        coreController = DI.injectOrFail(CoreController.self)
        controllerQueue = coreController.controllerQueue
        let databaseRepository = DI.injectOrFail(DatabaseRepositoryProtocol.self)
        try? databaseRepository.erase()
        EmbeddedBlockAppPresence.shared.reset()
    }

    @Test("A new endpoint keeps the remembered places")
    func endpointChangeKeepsPlaces() async throws {
        try await initialize(endpoint: "shop-app", domain: "api.maestra.io")
        rememberPlaces()

        try await initialize(endpoint: "shop-app-staging", domain: "api.maestra.io")

        #expect(storage.embeddedBlockPlaceRecords?.keys.sorted() == ["banner", "stories"])
        cleanup()
    }

    @Test("Switching back to the first endpoint keeps the remembered places too")
    func endpointChangeBackKeepsPlaces() async throws {
        try await initialize(endpoint: "shop-app", domain: "api.maestra.io")
        rememberPlaces()
        try await initialize(endpoint: "shop-app-staging", domain: "api.maestra.io")

        try await initialize(endpoint: "shop-app", domain: "api.maestra.io")

        #expect(storage.embeddedBlockPlaceRecords?.keys.sorted() == ["banner", "stories"])
        cleanup()
    }

    @Test("The same endpoint on another domain keeps the remembered places")
    func domainChangeKeepsPlaces() async throws {
        try await initialize(endpoint: "shop-app", domain: "api.maestra.io")
        rememberPlaces()

        try await initialize(endpoint: "shop-app", domain: "api-staging.example.com")

        #expect(storage.embeddedBlockPlaceRecords?.keys.sorted() == ["banner", "stories"])
        cleanup()
    }

    @Test("Repeating the same configuration keeps the remembered places")
    func sameConfigurationKeepsPlaces() async throws {
        try await initialize(endpoint: "shop-app", domain: "api.maestra.io")
        rememberPlaces()

        try await initialize(endpoint: "shop-app", domain: "api.maestra.io")

        #expect(storage.embeddedBlockPlaceRecords?.keys.sorted() == ["banner", "stories"])
        cleanup()
    }

    // MARK: - Helpers

    private func initialize(endpoint: String, domain: String) async throws {
        let configuration = try MaestraConfiguration(endpoint: endpoint, domain: domain)
        coreController.initialization(configuration: configuration)
        await waitForInitializationFinished()
    }

    private func rememberPlaces() {
        let memory = DI.injectOrFail(EmbeddedBlockPlaceRemembering.self)
        memory.rememberShownContent(at: "stories")
        memory.rememberShownContent(at: "banner")
    }

    private func waitForInitializationFinished() async {
        await withCheckedContinuation { continuation in
            controllerQueue.async {
                continuation.resume()
            }
        }
    }

    private func cleanup() {
        storage.reset()
        storage.userVisitCount = 0
        SessionTemporaryStorage.shared.erase()
        SessionTemporaryStorage.shared.isInstalledFromPersistenceStorageBeforeInitSDK = false
    }
}
