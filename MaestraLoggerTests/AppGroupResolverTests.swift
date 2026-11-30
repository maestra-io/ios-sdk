//
//  AppGroupResolverTests.swift
//  MaestraLoggerTests
//

import Testing
import Foundation
@_spi(Internal) @testable import MaestraLogger

@Suite("AppGroupResolver: new group, legacy fallback and one-time migration", .serialized)
final class AppGroupResolverTests {

    private let bundleId = "test.resolver.\(UUID().uuidString)"
    private let root = FileManager.default.temporaryDirectory
        .appendingPathComponent("AppGroupResolverTests-\(UUID().uuidString)", isDirectory: true)

    private var current: String { AppGroupResolver.prefix + bundleId }
    private var legacy: String { LegacyKeys.appGroupPrefix + bundleId }

    deinit {
        try? FileManager.default.removeItem(at: root)
        for id in [current, legacy] {
            UserDefaults(suiteName: id)?.removePersistentDomain(forName: id)
        }
    }

    private func environment(available: Set<String>) -> AppGroupResolver.Environment {
        let root = self.root
        return AppGroupResolver.Environment(
            containerURL: { id in
                guard available.contains(id) else { return nil }
                let url = root.appendingPathComponent(id, isDirectory: true)
                try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
                return url
            },
            defaults: { UserDefaults(suiteName: $0) }
        )
    }

    private func container(_ id: String) -> URL {
        let url = root.appendingPathComponent(id, isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func write(_ text: String, _ name: String, in id: String) throws {
        try Data(text.utf8).write(to: container(id).appendingPathComponent(name))
    }

    private func read(_ name: String, in id: String) -> String? {
        (try? Data(contentsOf: container(id).appendingPathComponent(name))).flatMap { String(data: $0, encoding: .utf8) }
    }

    @Test("Uses the new group when only it is available")
    func newGroupOnly() {
        let env = environment(available: [current])
        #expect(AppGroupResolver.identifier(forHostBundleId: bundleId, environment: env) == current)
        #expect(UserDefaults(suiteName: current)?.object(forKey: AppGroupResolver.migrationMarkerKey) == nil)
    }

    @Test("Falls back to the legacy group when the new one is not entitled")
    func legacyOnly() {
        let env = environment(available: [legacy])
        let id = AppGroupResolver.identifier(forHostBundleId: bundleId, environment: env)
        #expect(id == legacy)
        #expect(id.map(AppGroupResolver.isLegacy) == true)
    }

    @Test("Returns nil when neither group is available")
    func neither() {
        #expect(AppGroupResolver.identifier(forHostBundleId: bundleId, environment: environment(available: [])) == nil)
    }

    @Test("Copies legacy UserDefaults and the event-queue store into the new group exactly once")
    func migratesOnce() throws {
        let deviceUUIDKey = "MBPersistenceStorage-deviceUUID"
        let installKey = "MBPersistenceStorage-installationData"
        let old = try #require(UserDefaults(suiteName: legacy))
        old.set("legacy-uuid", forKey: deviceUUIDKey)
        old.set("01.01.2026 10:00:00", forKey: installKey)
        for name in AppGroupResolver.migratedFileNames {
            try write("legacy-\(name)", name, in: legacy)
        }

        let env = environment(available: [current, legacy])
        #expect(AppGroupResolver.identifier(forHostBundleId: bundleId, environment: env) == current)

        let new = try #require(UserDefaults(suiteName: current))
        #expect(new.string(forKey: deviceUUIDKey) == "legacy-uuid")
        #expect(new.string(forKey: installKey) == "01.01.2026 10:00:00")
        #expect(new.bool(forKey: AppGroupResolver.migrationMarkerKey))
        for name in AppGroupResolver.migratedFileNames {
            #expect(read(name, in: current) == "legacy-\(name)")
            #expect(read(name, in: legacy) == "legacy-\(name)")
        }

        old.set("changed-later", forKey: deviceUUIDKey)
        new.removeObject(forKey: installKey)
        _ = AppGroupResolver.identifier(forHostBundleId: bundleId, environment: env)
        #expect(new.string(forKey: deviceUUIDKey) == "legacy-uuid")
        #expect(new.object(forKey: installKey) == nil)
    }

    @Test("Never overwrites values or files already present in the new group")
    func keepsExistingData() throws {
        let deviceUUIDKey = "MBPersistenceStorage-deviceUUID"
        let apnsKey = "MBPersistenceStorage-apnsToken"
        let old = try #require(UserDefaults(suiteName: legacy))
        old.set("legacy-uuid", forKey: deviceUUIDKey)
        old.set("legacy-token", forKey: apnsKey)
        let new = try #require(UserDefaults(suiteName: current))
        new.set("current-uuid", forKey: deviceUUIDKey)
        let store = AppGroupResolver.migratedFileNames[0]
        try write("legacy-store", store, in: legacy)
        try write("current-store", store, in: current)

        _ = AppGroupResolver.identifier(forHostBundleId: bundleId, environment: environment(available: [current, legacy]))

        #expect(new.string(forKey: deviceUUIDKey) == "current-uuid")
        #expect(new.string(forKey: apnsKey) == "legacy-token")
        #expect(read(store, in: current) == "current-store")
    }
}
