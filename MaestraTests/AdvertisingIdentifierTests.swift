//
//  AdvertisingIdentifierTests.swift
//  MaestraTests
//
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
import Foundation
@testable import Maestra

@Suite(.serialized)
struct AdvertisingIdentifierTests {

    private let fetchedIDFA = UUID()
    private let appIDFA = UUID()

    private func makeProvider(storage: PersistenceStorage = MockPersistenceStorage()) -> AdvertisingIdentifierProvider {
        let fetchedIDFA = fetchedIDFA
        return AdvertisingIdentifierProvider(persistenceStorage: storage, fetchIDFA: { fetchedIDFA })
    }

    @Test
    func usesFetchedIDFAUntilTheAppSetsOne() {
        #expect(makeProvider().advertisingIdentifier() == fetchedIDFA)
    }

    @Test
    func usesTheIdentifierTheAppSet() {
        let provider = makeProvider()
        provider.setOverride(appIDFA)
        #expect(provider.advertisingIdentifier() == appIDFA)
    }

    @Test
    func nilFromTheAppMeansNoIDFA() {
        let provider = makeProvider()
        provider.setOverride(appIDFA)
        provider.setOverride(nil)
        #expect(provider.advertisingIdentifier() == nil)
    }

    @Test
    func zerosUUIDFromTheAppMeansNoIDFA() throws {
        let provider = makeProvider()
        let zeros = try #require(UUID(uuidString: "00000000-0000-0000-0000-000000000000"))
        provider.setOverride(zeros)
        #expect(provider.advertisingIdentifier() == nil)
    }

    @Test
    func identifierTheAppSetSurvivesANewStorageInstance() throws {
        let suiteName = "AdvertisingIdentifierTests"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        let originalDefaults = MaestraPersistenceStorage.defaults
        defaults.removePersistentDomain(forName: suiteName)
        defer {
            defaults.removePersistentDomain(forName: suiteName)
            MaestraPersistenceStorage.defaults = originalDefaults
        }

        makeProvider(storage: MaestraPersistenceStorage(defaults: defaults)).setOverride(appIDFA)
        let relaunched = makeProvider(storage: MaestraPersistenceStorage(defaults: defaults))

        #expect(relaunched.advertisingIdentifier() == appIDFA)
    }

    @Test
    func deviceUUIDComesFromTheResolvedIdentifier() {
        let appIDFA = appIDFA
        let fetcher = MaestraUtilitiesFetcher(advertisingIdentifier: { appIDFA })
        var deviceUUID: String?
        fetcher.getDeviceUUID { deviceUUID = $0 }
        #expect(deviceUUID == appIDFA.uuidString)
    }
}
