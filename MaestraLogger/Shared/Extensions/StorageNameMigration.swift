//
//  StorageNameMigration.swift
//  MaestraLogger
//
//  SPI: the Maestra module and the test targets reach it with `@_spi(Internal) import MaestraLogger`.
//

import Foundation

/// Moves data that SDK versions up to 3.0 stored under `MBPersistenceStorage-*` keys and the
/// `MBDatabase.sqlite` store to their current names.
///
/// Must run before anything reads storage: `renameKeys` before the persistence storage is built,
/// `renameStoreFiles` before the event-queue store is opened. It runs after `AppGroupResolver`, which
/// copies legacy App Group data under its stored names, so the rename covers that data too.
///
/// Both steps are idempotent and safe to run at the same time from the app and its extensions,
/// which share the App Group: a value is copied only into an empty key, a file is moved only to a
/// free name, and a move is an atomic rename.
@_spi(Internal) public enum StorageNameMigration {

    public static let keyPrefix = "MaestraPersistenceStorage-"
    static let legacyKeyPrefix = "MBPersistenceStorage-"

    /// Name of the event-queue SQLite store (without `.sqlite`).
    public static let storeName = "MaestraDatabase"
    static let legacyStoreName = "MBDatabase"

    public static func storeFileNames(_ storeName: String) -> [String] {
        ["\(storeName).sqlite", "\(storeName).sqlite-wal", "\(storeName).sqlite-shm"]
    }

    static func isStorageKey(_ key: String) -> Bool {
        key.hasPrefix(keyPrefix) || key.hasPrefix(legacyKeyPrefix)
    }

    /// Copies every legacy key into its new name unless that already holds a value, then removes the legacy key.
    public static func renameKeys(in defaults: UserDefaults) {
        let legacy = defaults.dictionaryRepresentation().filter { $0.key.hasPrefix(legacyKeyPrefix) }
        for (key, value) in legacy {
            let newKey = keyPrefix + key.dropFirst(legacyKeyPrefix.count)
            if defaults.object(forKey: newKey) == nil {
                defaults.set(value, forKey: newKey)
            }
            defaults.removeObject(forKey: key)
        }
    }

    /// Renames the legacy store and its sidecars in `directory`.
    ///
    /// Skipped when a store under the new name already exists: moving only the old WAL next to it
    /// would corrupt it. Sidecars move before the main file, so whoever finds the main file under the
    /// new name also finds its WAL.
    public static func renameStoreFiles(in directory: URL, fileManager: FileManager = .default) {
        let legacy = storeFileNames(legacyStoreName).map { directory.appendingPathComponent($0) }
        let current = storeFileNames(storeName).map { directory.appendingPathComponent($0) }
        guard fileManager.fileExists(atPath: legacy[0].path), !fileManager.fileExists(atPath: current[0].path) else {
            return
        }

        for index in [1, 2, 0] where fileManager.fileExists(atPath: legacy[index].path) {
            do {
                try fileManager.moveItem(at: legacy[index], to: current[index])
            } catch {
                // Another process may have moved it first; the next launch retries whatever is left.
                Logger.common(message: "[StorageNameMigration] Failed to move \(legacy[index].lastPathComponent): \(error.localizedDescription)",
                              level: .error, category: .database)
            }
        }
    }
}
