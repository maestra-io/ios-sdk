//
//  AppGroupResolver.swift
//  MaestraLogger
//

import Foundation

/// Picks the App Group the SDK stores its data in and carries data over from the pre-rename group.
///
/// Order: `group.io.maestra.<bundleId>` if its container is available, otherwise the legacy group
/// (`LegacyKeys.appGroupPrefix + bundleId`), otherwise none. When both containers are available the
/// legacy UserDefaults suite and event-queue store are copied into the new group once, before the
/// SDK opens anything there. Existing values in the new group are never overwritten and the legacy
/// group is left untouched.
public enum AppGroupResolver {

    public static let prefix = "group.io.maestra."

    /// Event-queue Core Data store of the main SDK module (`Constants.Database.mombName`).
    static let migratedFileNames = ["MBDatabase.sqlite", "MBDatabase.sqlite-wal", "MBDatabase.sqlite-shm"]

    /// Prefix of every `MBPersistenceStorage` key; used when the suite's own domain can't be read.
    static let storageKeyPrefix = "MBPersistenceStorage-"

    static let migrationMarkerKey = "MBPersistenceStorage-legacyAppGroupMigrated"

    struct Environment {
        var containerURL: (String) -> URL?
        var defaults: (String) -> UserDefaults?

        static let live = Environment(
            containerURL: { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) },
            defaults: { UserDefaults(suiteName: $0) }
        )
    }

    private static let lock = NSLock()

    public static func identifier(forHostBundleId bundleId: String) -> String? {
        identifier(forHostBundleId: bundleId, environment: .live)
    }

    public static func isLegacy(_ identifier: String) -> Bool {
        identifier.hasPrefix(LegacyKeys.appGroupPrefix)
    }

    static func identifier(forHostBundleId bundleId: String, environment: Environment) -> String? {
        let current = prefix + bundleId
        let legacy = LegacyKeys.appGroupPrefix + bundleId
        let legacyAvailable = environment.containerURL(legacy) != nil

        guard environment.containerURL(current) != nil else {
            return legacyAvailable ? legacy : nil
        }
        if legacyAvailable {
            lock.lock()
            defer { lock.unlock() }
            migrate(from: legacy, to: current, environment: environment)
        }
        return current
    }

    static func migrate(from legacy: String, to current: String, environment: Environment) {
        guard let target = environment.defaults(current),
              !target.bool(forKey: migrationMarkerKey) else {
            return
        }

        if let source = environment.defaults(legacy) {
            let values = source.persistentDomain(forName: legacy)
                ?? source.dictionaryRepresentation().filter { $0.key.hasPrefix(storageKeyPrefix) }
            for (key, value) in values where target.object(forKey: key) == nil {
                target.set(value, forKey: key)
            }
        }

        if let sourceDir = environment.containerURL(legacy),
           let targetDir = environment.containerURL(current) {
            let fileManager = FileManager.default
            for name in migratedFileNames {
                let from = sourceDir.appendingPathComponent(name)
                let to = targetDir.appendingPathComponent(name)
                guard fileManager.fileExists(atPath: from.path), !fileManager.fileExists(atPath: to.path) else {
                    continue
                }
                try? fileManager.copyItem(at: from, to: to)
            }
        }

        target.set(true, forKey: migrationMarkerKey)
    }
}
