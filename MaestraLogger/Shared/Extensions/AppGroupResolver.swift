//
//  AppGroupResolver.swift
//  MaestraLogger
//

import Foundation

/// Picks the App Group the SDK stores its data in and carries data over from a legacy group.
///
/// The legacy group is whatever the host sets in the `MaestraLegacyAppGroup` Info.plist key of the
/// running bundle (the app and each extension have their own Info.plist). Without that key there is
/// no legacy lookup at all.
///
/// Order: `group.io.maestra.<bundleId>` if its container is available, otherwise the legacy group,
/// otherwise none. When both containers are available the legacy UserDefaults suite and event-queue
/// store are copied into the new group once, before the SDK opens anything there. Existing values in
/// the new group are never overwritten and the legacy group is left untouched. Data is copied under
/// its stored names; `StorageNameMigration` renames it afterwards.
public enum AppGroupResolver {

    public static let prefix = "group.io.maestra."

    /// Info.plist key holding the full id of the App Group the app used before `group.io.maestra.<bundleId>`.
    public static let legacyAppGroupInfoKey = "MaestraLegacyAppGroup"

    /// Event-queue store files under both the current and the pre-4.0 name.
    static let migratedFileNames = StorageNameMigration.storeFileNames(StorageNameMigration.storeName)
        + StorageNameMigration.storeFileNames(StorageNameMigration.legacyStoreName)

    static let migrationMarkerKey = "MaestraPersistenceStorage-legacyAppGroupMigrated"

    /// The marker as 3.0.0 wrote it; an install that already migrated must not copy again.
    static let previousMigrationMarkerKey = "MBPersistenceStorage-legacyAppGroupMigrated"

    struct Environment {
        var containerURL: (String) -> URL?
        var defaults: (String) -> UserDefaults?
        var legacyIdentifier: () -> String?

        static let live = Environment(
            containerURL: { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) },
            defaults: { UserDefaults(suiteName: $0) },
            legacyIdentifier: {
                AppGroupResolver.legacyIdentifier(fromInfoValue: Bundle.main.object(forInfoDictionaryKey: legacyAppGroupInfoKey))
            }
        )
    }

    private static let lock = NSLock()

    public static func identifier(forHostBundleId bundleId: String) -> String? {
        identifier(forHostBundleId: bundleId, environment: .live)
    }

    /// Whether `identifier` is the legacy App Group configured in `MaestraLegacyAppGroup`.
    public static func isLegacy(_ identifier: String) -> Bool {
        isLegacy(identifier, environment: .live)
    }

    static func isLegacy(_ identifier: String, environment: Environment) -> Bool {
        environment.legacyIdentifier() == identifier
    }

    static func legacyIdentifier(fromInfoValue value: Any?) -> String? {
        guard let string = value as? String else { return nil }
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    static func identifier(forHostBundleId bundleId: String, environment: Environment) -> String? {
        let current = prefix + bundleId
        let currentAvailable = environment.containerURL(current) != nil

        guard let legacy = environment.legacyIdentifier(), legacy != current else {
            return currentAvailable ? current : nil
        }
        let legacyAvailable = environment.containerURL(legacy) != nil

        guard currentAvailable else {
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
              !target.bool(forKey: migrationMarkerKey),
              !target.bool(forKey: previousMigrationMarkerKey) else {
            return
        }

        if let source = environment.defaults(legacy) {
            let values = source.persistentDomain(forName: legacy)
                ?? source.dictionaryRepresentation().filter { StorageNameMigration.isStorageKey($0.key) }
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
