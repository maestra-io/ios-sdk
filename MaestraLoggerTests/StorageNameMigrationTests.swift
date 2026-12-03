//
//  StorageNameMigrationTests.swift
//  MaestraLoggerTests
//

import Testing
import Foundation
@_spi(Internal) @testable import MaestraLogger

@Suite("StorageNameMigration: pre-4.0 keys and store files move to current names")
struct StorageNameMigrationTests {

    private func makeDefaults() throws -> (UserDefaults, String) {
        let name = "test.storage-rename.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        return (defaults, name)
    }

    private func makeDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("StorageNameMigrationTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func contents(_ name: String, in directory: URL) -> String? {
        (try? Data(contentsOf: directory.appendingPathComponent(name))).flatMap { String(data: $0, encoding: .utf8) }
    }

    @Test("Copies legacy keys to empty new keys, keeps existing new values, removes legacy keys; idempotent")
    func renamesKeys() throws {
        let (defaults, name) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        let shown: [String: [Date]] = ["inapp-1": [Date(timeIntervalSince1970: 1_700_000_000)]]
        defaults.set("legacy-uuid", forKey: "MBPersistenceStorage-deviceUUID")
        defaults.set(shown, forKey: "MBPersistenceStorage-shownDatesByInApp")
        defaults.set("legacy-token", forKey: "MBPersistenceStorage-apnsToken")
        defaults.set("current-token", forKey: "MaestraPersistenceStorage-apnsToken")
        defaults.set("unrelated", forKey: "SomeOtherKey")

        StorageNameMigration.renameKeys(in: defaults)
        StorageNameMigration.renameKeys(in: defaults)

        #expect(defaults.string(forKey: "MaestraPersistenceStorage-deviceUUID") == "legacy-uuid")
        #expect(defaults.object(forKey: "MaestraPersistenceStorage-shownDatesByInApp") as? [String: [Date]] == shown)
        #expect(defaults.string(forKey: "MaestraPersistenceStorage-apnsToken") == "current-token")
        #expect(defaults.string(forKey: "SomeOtherKey") == "unrelated")
        let leftovers = defaults.dictionaryRepresentation().keys.filter { $0.hasPrefix("MBPersistenceStorage-") }
        #expect(leftovers.isEmpty)
    }

    @Test("Moves the store and its sidecars; a second run does nothing")
    func renamesStoreFiles() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        for suffix in ["", "-wal", "-shm"] {
            try Data("old\(suffix)".utf8).write(to: directory.appendingPathComponent("MBDatabase.sqlite\(suffix)"))
        }

        StorageNameMigration.renameStoreFiles(in: directory)
        StorageNameMigration.renameStoreFiles(in: directory)

        for suffix in ["", "-wal", "-shm"] {
            #expect(contents("MaestraDatabase.sqlite\(suffix)", in: directory) == "old\(suffix)")
            #expect(contents("MBDatabase.sqlite\(suffix)", in: directory) == nil)
        }
    }

    @Test("Leaves both stores alone when one already exists under the new name, so no WAL is mixed in")
    func keepsExistingStore() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        try Data("old".utf8).write(to: directory.appendingPathComponent("MBDatabase.sqlite"))
        try Data("old-wal".utf8).write(to: directory.appendingPathComponent("MBDatabase.sqlite-wal"))
        try Data("new".utf8).write(to: directory.appendingPathComponent("MaestraDatabase.sqlite"))

        StorageNameMigration.renameStoreFiles(in: directory)

        #expect(contents("MaestraDatabase.sqlite", in: directory) == "new")
        #expect(contents("MaestraDatabase.sqlite-wal", in: directory) == nil)
        #expect(contents("MBDatabase.sqlite-wal", in: directory) == "old-wal")
    }

    @Test("Pins the current on-device names")
    func currentNames() {
        #expect(StorageNameMigration.keyPrefix == "MaestraPersistenceStorage-")
        #expect(StorageNameMigration.storeName == "MaestraDatabase")
        #expect(AppGroupResolver.legacyAppGroupInfoKey == "MaestraLegacyAppGroup")
    }
}
