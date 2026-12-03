//
//  AppGroupUnavailableTests.swift
//  MaestraTests
//
//  Copyright © 2026 Maestra. All rights reserved.
//

import Testing
import Foundation
import CoreData
@_spi(Internal) @testable import MaestraLogger
@testable import Maestra

@Suite("App Group unavailable — core SDK fallback", .serialized)
struct AppGroupUnavailableTests {

    private struct EmptyAppGroupUtilitiesFetcher: UtilitiesFetcher {
        var appVerson: String? { "1.0.0" }
        var sdkVersion: String? { "test" }
        var hostApplicationName: String? { "io.maestra.MaestraTests" }
        var applicationGroupIdentifier: String { "" }
        func getDeviceUUID(completion: @escaping (String) -> Void) { completion(UUID().uuidString) }
    }

    @Test
    func coreFetcherResolvesWithoutTrapping() {
        let id = MaestraUtilitiesFetcher().applicationGroupIdentifier
        #expect(id.isEmpty || id.hasPrefix(AppGroupResolver.prefix) || AppGroupResolver.isLegacy(id))
    }

    @Test
    func persistenceStorageFallsBackToStandardWhenAppGroupEmpty() {
        let savedBuilder = MaestraInject.buildTestContainer
        let savedMode = MaestraInject.mode
        let savedDefaults = MaestraPersistenceStorage.defaults
        defer {
            MaestraInject.buildTestContainer = savedBuilder
            MaestraInject.mode = savedMode
            MaestraPersistenceStorage.defaults = savedDefaults
        }

        MaestraInject.buildTestContainer = {
            let container = MaestraContainer()
            container.register(UtilitiesFetcher.self) { EmptyAppGroupUtilitiesFetcher() }
            return container.registerReplaceableUtilities()
        }
        MaestraInject.mode = .test

        let storage = DI.injectOrFail(PersistenceStorage.self)
        #expect(storage is MaestraPersistenceStorage)
        #expect(MaestraPersistenceStorage.defaults === UserDefaults.standard)
    }

    @Test(arguments: [nil, ""] as [String?])
    func eventsStoreFallsBackToLocalDirectory(groupId: String?) {
        let saved = MaestraPersistentContainer.applicationGroupIdentifier
        defer { MaestraPersistentContainer.applicationGroupIdentifier = saved }

        MaestraPersistentContainer.applicationGroupIdentifier = groupId
        #expect(MaestraPersistentContainer.defaultDirectoryURL() == NSPersistentContainer.defaultDirectoryURL())
    }
}

@Suite("App Group storage-transition reporter")
struct AppGroupStorageTransitionReporterTests {

    private func makeStore(_ name: String, installed: Bool) -> UserDefaults {
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        if installed {
            defaults.set("23.05.2026 10:00:00", forKey: MaestraPersistenceStorage.installationDataKey)
        }
        return defaults
    }

    @Test("Reports only when install state is in BOTH stores, on every call rather than once, and never mutates either store",
          arguments: [
            (active: true,  local: true,  expectReport: true),
            (active: false, local: true,  expectReport: false),
            (active: true,  local: false, expectReport: false),
            (active: false, local: false, expectReport: false),
          ])
    func reportsOnlyWhenInstalledInBothStores(active: Bool, local: Bool, expectReport: Bool) {
        let activeName = "test.appgroup.active.\(active).\(local)"
        let localName = "test.appgroup.local.\(active).\(local)"
        let activeStore = makeStore(activeName, installed: active)
        let localStore = makeStore(localName, installed: local)
        defer {
            activeStore.removePersistentDomain(forName: activeName)
            localStore.removePersistentDomain(forName: localName)
        }

        let reporter = AppGroupStorageTransitionReporter(activeDefaults: activeStore, localDefaults: localStore)

        #expect(reporter.reportIfNeeded() == expectReport)
        #expect(MaestraPersistenceStorage.isInstalled(in: localStore) == local)
        #expect(MaestraPersistenceStorage.isInstalled(in: activeStore) == active)
        #expect(reporter.reportIfNeeded() == expectReport)
    }

    @Test("No report in local fallback (App Group unavailable → active store IS the local store)")
    func noReportInFallback() {
        let name = "test.appgroup.fallback"
        let store = makeStore(name, installed: true)
        defer { store.removePersistentDomain(forName: name) }

        let didReport = AppGroupStorageTransitionReporter(activeDefaults: store, localDefaults: store)
            .reportIfNeeded()

        #expect(didReport == false)
        #expect(MaestraPersistenceStorage.isInstalled(in: store) == true)
    }

    @Test("A separate UserDefaults suite does not read through to .standard's install marker")
    func suiteDoesNotReadThroughToStandard() {
        let key = MaestraPersistenceStorage.installationDataKey
        let group = "group.io.maestra.ReadThroughProbe"
        let suite = UserDefaults(suiteName: group)!

        let savedStandard = UserDefaults.standard.object(forKey: key)
        defer {
            if let savedStandard { UserDefaults.standard.set(savedStandard, forKey: key) }
            else { UserDefaults.standard.removeObject(forKey: key) }
            suite.removePersistentDomain(forName: group)
        }

        suite.removePersistentDomain(forName: group)
        UserDefaults.standard.set("23.05.2026 10:00:00", forKey: key)

        #expect(MaestraPersistenceStorage.isInstalled(in: .standard) == true)
        #expect(MaestraPersistenceStorage.isInstalled(in: suite) == false)
    }
}

@Suite("Legacy App Group + storage rename — event queue and frequency data survive", .serialized)
struct LegacyAppGroupEventQueueMigrationTests {

    private let fileManager = FileManager.default
    private let legacyStoreFiles = StorageNameMigration.storeFileNames(StorageNameMigration.legacyStoreName)

    /// Key as SDK versions up to 3.0 stored it.
    private func legacyKey(_ name: String) -> String { StorageNameMigration.legacyKeyPrefix + name }

    @Test("The SDK store and the resolver agree on the store file names")
    func migratedFileNamesMatchEventStore() {
        let store = "\(Constants.Database.storeName).sqlite"
        #expect(Constants.Database.storeName == "MaestraDatabase")
        #expect(Array(AppGroupResolver.migratedFileNames.prefix(3)) == [store, store + "-wal", store + "-shm"])
    }

    @Test("The renamed Core Data model still opens stores created by the pre-4.0 model without migration")
    func modelRenameKeepsStoreCompatibility() throws {
        let modelURL = try #require(Bundle(for: MaestraDatabaseRepository.self)
            .url(forResource: Constants.Database.mombName, withExtension: "momd"))
        let model = try #require(NSManagedObjectModel(contentsOf: modelURL))
        // Entity hash of CDEvent in the 3.0.0 model, read from its compiled .momd.
        let previousHash = try #require(Data(base64Encoded: "phXd94MzadvScrIMQLu+und/dUEZR5UVlb2/dGK/Deo="))
        let previousStoreMetadata: [String: Any] = [
            NSStoreTypeKey: NSSQLiteStoreType,
            NSStoreModelVersionHashesKey: ["CDEvent": previousHash],
        ]

        #expect(Constants.Database.mombName == "MaestraDatabase")
        #expect(model.entityVersionHashesByName == ["CDEvent": previousHash])
        #expect(model.isConfiguration(withName: nil, compatibleWithStoreMetadata: previousStoreMetadata))
    }

    private func open(_ url: URL) throws -> (NSPersistentContainer, MaestraDatabaseRepository) {
        let description = NSPersistentStoreDescription(url: url)
        description.type = NSSQLiteStoreType
        let container = try DatabaseLoader(persistentStoreDescriptions: [description]).loadPersistentContainer()
        return (container, try MaestraDatabaseRepository(persistentContainer: container))
    }

    private func close(_ container: NSPersistentContainer) throws {
        for store in container.persistentStoreCoordinator.persistentStores {
            try container.persistentStoreCoordinator.remove(store)
        }
    }

    @Test("Pre-4.0 data in the legacy group: App Group copy, then key and file rename, keeps the queue and in-app history")
    func legacyGroupDataSurvives() throws {
        let root = fileManager.temporaryDirectory.appendingPathComponent("LegacyQueue-\(UUID().uuidString)")
        let bundleId = "test.queue.\(UUID().uuidString)"
        let legacy = "group.previous.\(bundleId)"
        let current = AppGroupResolver.prefix + bundleId
        let legacyDir = root.appendingPathComponent("legacy")
        let currentDir = root.appendingPathComponent("current")
        try fileManager.createDirectory(at: legacyDir, withIntermediateDirectories: true)
        try fileManager.createDirectory(at: currentDir, withIntermediateDirectories: true)
        let savedDefaults = MaestraPersistenceStorage.defaults
        defer {
            MaestraPersistenceStorage.defaults = savedDefaults
            try? fileManager.removeItem(at: root)
            UserDefaults(suiteName: current)?.removePersistentDomain(forName: current)
            UserDefaults(suiteName: legacy)?.removePersistentDomain(forName: legacy)
        }

        // State left by 3.0.0 in the legacy group.
        let event = Event(type: .installed, body: "{}")
        let (legacyContainer, legacyRepository) = try open(legacyDir.appendingPathComponent(legacyStoreFiles[0]))
        try legacyRepository.create(event: event)
        try close(legacyContainer)
        let shownDates: [String: [Date]] = ["inapp-1": [Date(timeIntervalSince1970: 1_700_000_000)]]
        let legacyDefaults = try #require(UserDefaults(suiteName: legacy))
        legacyDefaults.set(shownDates, forKey: legacyKey("shownDatesByInApp"))
        legacyDefaults.set(["inapp-1": Date(timeIntervalSince1970: 1_700_000_000)], forKey: legacyKey("shownInAppsDictionary"))
        legacyDefaults.set("legacy-uuid", forKey: legacyKey("deviceUUID"))

        let environment = AppGroupResolver.Environment(
            containerURL: { $0 == legacy ? legacyDir : ($0 == current ? currentDir : nil) },
            defaults: { UserDefaults(suiteName: $0) },
            legacyIdentifier: { legacy }
        )
        #expect(AppGroupResolver.identifier(forHostBundleId: bundleId, environment: environment) == current)

        // What the SDK does next, in this order, before reading storage or opening the store.
        let currentDefaults = try #require(UserDefaults(suiteName: current))
        StorageNameMigration.renameKeys(in: currentDefaults)
        StorageNameMigration.renameStoreFiles(in: currentDir)

        let storage = MaestraPersistenceStorage(defaults: currentDefaults)
        #expect(storage.shownDatesByInApp == shownDates)
        #expect(storage.shownInappsDictionary?["inapp-1"] == Date(timeIntervalSince1970: 1_700_000_000))
        #expect(storage.deviceUUID == "legacy-uuid")
        #expect(currentDefaults.dictionaryRepresentation().keys.contains { $0.hasPrefix(StorageNameMigration.legacyKeyPrefix) } == false)

        #expect(fileManager.fileExists(atPath: currentDir.appendingPathComponent(legacyStoreFiles[0]).path) == false)
        let (_, migrated) = try open(currentDir.appendingPathComponent("\(Constants.Database.storeName).sqlite"))
        #expect(try migrated.countEvents() == 1)
        #expect(try migrated.readEvent(by: event.transactionId)?.type == .installed)
    }

    @Test("In-place upgrade without an App Group change: frequency data and queued events survive the rename")
    func inPlaceUpgradeSurvives() throws {
        let dir = fileManager.temporaryDirectory.appendingPathComponent("InPlace-\(UUID().uuidString)")
        try fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        let suite = "test.inplace.\(UUID().uuidString)"
        let savedDefaults = MaestraPersistenceStorage.defaults
        defer {
            MaestraPersistenceStorage.defaults = savedDefaults
            try? fileManager.removeItem(at: dir)
            UserDefaults(suiteName: suite)?.removePersistentDomain(forName: suite)
        }

        let event = Event(type: .installed, body: "{}")
        let (oldContainer, oldRepository) = try open(dir.appendingPathComponent(legacyStoreFiles[0]))
        try oldRepository.create(event: event)
        try close(oldContainer)
        let defaults = try #require(UserDefaults(suiteName: suite))
        let shownDates: [String: [Date]] = ["inapp-2": [Date(timeIntervalSince1970: 1_750_000_000)]]
        defaults.set(shownDates, forKey: legacyKey("shownDatesByInApp"))
        defaults.set(3, forKey: legacyKey("userVisitCount"))

        StorageNameMigration.renameKeys(in: defaults)
        StorageNameMigration.renameStoreFiles(in: dir)

        let storage = MaestraPersistenceStorage(defaults: defaults)
        #expect(storage.shownDatesByInApp == shownDates)
        #expect(storage.userVisitCount == 3)
        let (_, repository) = try open(dir.appendingPathComponent("\(Constants.Database.storeName).sqlite"))
        #expect(try repository.countEvents() == 1)
    }
}
