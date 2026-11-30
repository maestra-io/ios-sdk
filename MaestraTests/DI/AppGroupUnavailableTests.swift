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
        let id = MBUtilitiesFetcher().applicationGroupIdentifier
        #expect(id.isEmpty || id.hasPrefix(AppGroupResolver.prefix) || AppGroupResolver.isLegacy(id))
    }

    @Test
    func persistenceStorageFallsBackToStandardWhenAppGroupEmpty() {
        let savedBuilder = MBInject.buildTestContainer
        let savedMode = MBInject.mode
        let savedDefaults = MBPersistenceStorage.defaults
        defer {
            MBInject.buildTestContainer = savedBuilder
            MBInject.mode = savedMode
            MBPersistenceStorage.defaults = savedDefaults
        }

        MBInject.buildTestContainer = {
            let container = MBContainer()
            container.register(UtilitiesFetcher.self) { EmptyAppGroupUtilitiesFetcher() }
            return container.registerReplaceableUtilities()
        }
        MBInject.mode = .test

        let storage = DI.injectOrFail(PersistenceStorage.self)
        #expect(storage is MBPersistenceStorage)
        #expect(MBPersistenceStorage.defaults === UserDefaults.standard)
    }

    @Test(arguments: [nil, ""] as [String?])
    func eventsStoreFallsBackToLocalDirectory(groupId: String?) {
        let saved = MBPersistentContainer.applicationGroupIdentifier
        defer { MBPersistentContainer.applicationGroupIdentifier = saved }

        MBPersistentContainer.applicationGroupIdentifier = groupId
        #expect(MBPersistentContainer.defaultDirectoryURL() == NSPersistentContainer.defaultDirectoryURL())
    }
}

@Suite("App Group storage-transition reporter")
struct AppGroupStorageTransitionReporterTests {

    private func makeStore(_ name: String, installed: Bool) -> UserDefaults {
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        if installed {
            defaults.set("23.05.2026 10:00:00", forKey: MBPersistenceStorage.installationDataKey)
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
        #expect(MBPersistenceStorage.isInstalled(in: localStore) == local)
        #expect(MBPersistenceStorage.isInstalled(in: activeStore) == active)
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
        #expect(MBPersistenceStorage.isInstalled(in: store) == true)
    }

    @Test("A separate UserDefaults suite does not read through to .standard's install marker")
    func suiteDoesNotReadThroughToStandard() {
        let key = MBPersistenceStorage.installationDataKey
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

        #expect(MBPersistenceStorage.isInstalled(in: .standard) == true)
        #expect(MBPersistenceStorage.isInstalled(in: suite) == false)
    }
}

@Suite("Legacy App Group migration — event queue survives", .serialized)
struct LegacyAppGroupEventQueueMigrationTests {

    @Test("Resolver copies exactly the files of the SDK event-queue store")
    func migratedFileNamesMatchEventStore() {
        let store = "\(Constants.Database.mombName).sqlite"
        #expect(AppGroupResolver.migratedFileNames == [store, store + "-wal", store + "-shm"])
    }

    @Test("A queued event written under the legacy group is readable from the new group after migration")
    func queuedEventSurvives() throws {
        let fileManager = FileManager.default
        let root = fileManager.temporaryDirectory.appendingPathComponent("LegacyQueue-\(UUID().uuidString)")
        let bundleId = "test.queue.\(UUID().uuidString)"
        let legacy = LegacyKeys.appGroupPrefix + bundleId
        let current = AppGroupResolver.prefix + bundleId
        let legacyDir = root.appendingPathComponent("legacy")
        let currentDir = root.appendingPathComponent("current")
        try fileManager.createDirectory(at: legacyDir, withIntermediateDirectories: true)
        try fileManager.createDirectory(at: currentDir, withIntermediateDirectories: true)
        defer {
            try? fileManager.removeItem(at: root)
            UserDefaults(suiteName: current)?.removePersistentDomain(forName: current)
            UserDefaults(suiteName: legacy)?.removePersistentDomain(forName: legacy)
        }

        func open(_ dir: URL) throws -> (NSPersistentContainer, MBDatabaseRepository) {
            let description = NSPersistentStoreDescription(url: dir.appendingPathComponent(AppGroupResolver.migratedFileNames[0]))
            description.type = NSSQLiteStoreType
            let container = try DatabaseLoader(persistentStoreDescriptions: [description]).loadPersistentContainer()
            return (container, try MBDatabaseRepository(persistentContainer: container))
        }

        let event = Event(type: .installed, body: "{}")
        do {
            let (container, repository) = try open(legacyDir)
            try repository.create(event: event)
            for store in container.persistentStoreCoordinator.persistentStores {
                try container.persistentStoreCoordinator.remove(store)
            }
        }

        let environment = AppGroupResolver.Environment(
            containerURL: { $0 == legacy ? legacyDir : ($0 == current ? currentDir : nil) },
            defaults: { UserDefaults(suiteName: $0) }
        )
        #expect(AppGroupResolver.identifier(forHostBundleId: bundleId, environment: environment) == current)

        let (_, migrated) = try open(currentDir)
        #expect(try migrated.countEvents() == 1)
        #expect(try migrated.readEvent(by: event.transactionId)?.type == .installed)
    }
}
