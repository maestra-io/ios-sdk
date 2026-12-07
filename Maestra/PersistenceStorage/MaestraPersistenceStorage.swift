//
//  MaestraPersistenceStorage.swift
//  Maestra
//
//  Created by Maksim Kazachkov on 02.02.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

class MaestraPersistenceStorage: PersistenceStorage {

    var onDidChange: (() -> Void)?

    // MARK: - Dependency
    static var defaults: UserDefaults = .standard

    // MARK: - Property
    var isInstalled: Bool {
        installationDateString != nil
    }

    var installationDate: Date? {
        get {
            if let dateString = installationDateString {
                return dateString.toDate(withFormat: .utc)
            } else {
                return nil
            }
        }
        set {
            if let date = newValue {
                installationDateString = date.toString(withFormat: .utc)
            } else {
                installationDateString = nil
            }
        }
    }

    var firstInitializationDateTime: Date? {
        get {
            if let dateString = firstInitializationDateTimeString {
                return dateString.toDate(withFormat: .utc)
            } else {
                return nil
            }
        }
        set {
            if let date = newValue {
                firstInitializationDateTimeString = date.toString(withFormat: .utc)
            } else {
                firstInitializationDateTimeString = nil
            }
        }
    }

    var apnsTokenSaveDate: Date? {
        get {
            if let dateString = apnsTokenSaveDateString {
                return dateString.toDate(withFormat: .utc)
            } else {
                return nil
            }
        }
        set {
            if let date = newValue {
                apnsTokenSaveDateString = date.toString(withFormat: .utc)
            } else {
                apnsTokenSaveDateString = nil
            }
        }
    }
    
    var lastInfoUpdateDate: Date? {
        get {
            if let dateString = lastInfoUpdateDateString {
                return dateString.toDate(withFormat: .utc)
            } else {
                return nil
            }
        }
        
        set {
            if let date = newValue {
                lastInfoUpdateDateString = date.toString(withFormat: .utc)
            } else {
                lastInfoUpdateDateString = nil
            }
        }
    }

    var deprecatedEventsRemoveDate: Date? {
        get {
            if let dateString = deprecatedEventsRemoveDateString {
                return dateString.toDate(withFormat: .utc)
            } else {
                return nil
            }
        }
        set {
            if let date = newValue {
                deprecatedEventsRemoveDateString = date.toString(withFormat: .utc)
            } else {
                deprecatedEventsRemoveDateString = nil
            }
        }
    }

    var configuration: MaestraConfiguration? {
        get {
            guard let data = configurationData else {
                return nil
            }
            return try? JSONDecoder().decode(MaestraConfiguration.self, from: data)
        }
        set {
            if let data = newValue {
                configurationData = try? JSONEncoder().encode(data)
            } else {
                configurationData = nil
            }
        }
    }

    var configDownloadDate: Date? {
        get {
            if let dateString = configDownloadDateString {
                return dateString.toDate(withFormat: .utc)
            } else {
                return nil
            }
        }
        set {
            if let date = newValue {
                configDownloadDateString = date.toString(withFormat: .utc)
            } else {
                configDownloadDateString = nil
            }
        }
    }

    init(defaults: UserDefaults) {
        MaestraPersistenceStorage.defaults = defaults
    }

    @UserDefaultsWrapper(key: .deviceUUID, defaultValue: nil)
    var deviceUUID: String? {
        didSet {
            configuration?.previousDeviceUUID = deviceUUID
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .installationId, defaultValue: nil)
    var installationId: String? {
        didSet {
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .apnsToken, defaultValue: nil)
    var apnsToken: String? {
        didSet {
            apnsTokenSaveDate = Date()
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .shownDatesByInApp, defaultValue: [:])
    var shownDatesByInApp: [String: [Date]]?

    @UserDefaultsWrapper(key: .lastInappStateChangeDate, defaultValue: nil)
    var lastInappStateChangeDate: Date?

    @UserDefaultsWrapper(key: .handledlogRequestIds, defaultValue: nil)
    var handledlogRequestIds: [String]?

    @UserDefaultsWrapper(key: .imageLoadingMaxTimeInSeconds, defaultValue: nil)
    var imageLoadingMaxTimeInSeconds: Double?

    @UserDefaultsWrapper(key: .apnsTokenSaveDate, defaultValue: nil)
    private var apnsTokenSaveDateString: String? {
        didSet {
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .deprecatedEventsRemoveDate, defaultValue: nil)
    private var deprecatedEventsRemoveDateString: String? {
        didSet {
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .configurationData, defaultValue: nil)
    private var configurationData: Data? {
        didSet {
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .isNotificationsEnabled, defaultValue: nil)
    var isNotificationsEnabled: Bool? {
        didSet {
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .installationData, defaultValue: nil)
    private var installationDateString: String? {
        didSet {
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .firstInitializationDateTime, defaultValue: nil)
    private var firstInitializationDateTimeString: String? {
        didSet {
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .needUpdateInfoOnce, defaultValue: nil)
    var needUpdateInfoOnce: Bool? {
        didSet {
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .userVisitCount, defaultValue: 0)
    var userVisitCount: Int? {
        didSet {
            onDidChange?()
        }
    }

    @UserDefaultsWrapper(key: .versionCodeForMigration, defaultValue: 0)
    var versionCodeForMigration: Int?

    @UserDefaultsWrapper(key: .configDownloadDate, defaultValue: nil)
    private var configDownloadDateString: String? {
        didSet {
            onDidChange?()
        }
    }
    
    @UserDefaultsWrapper(key: .lastInfoUpdateTime, defaultValue: nil)
    var lastInfoUpdateDateString: String? {
        didSet {
            onDidChange?()
        }
    }
    
    @UserDefaultsWrapper(key: .applicationInfoUpdateVersion, defaultValue: nil)
    var applicationInfoUpdateVersion: Int?
    
    @UserDefaultsWrapper(key: .applicationInstanceId, defaultValue: nil)
    var applicationInstanceId: String?

    @UserDefaultsWrapper(key: .webViewLocalStateVersion, defaultValue: nil)
    var webViewLocalStateVersion: Int?

    @UserDefaultsWrapper(key: .webViewLearnedHosts, defaultValue: nil)
    var webViewLearnedHosts: [String: [String]]?

    @UserDefaultsWrapper(key: .embeddedBlockPlaceRecords, defaultValue: nil)
    var embeddedBlockPlaceRecords: [String: Data]?

    @UserDefaultsWrapper(key: .isAdvertisingIdentifierOverridden, defaultValue: nil)
    var isAdvertisingIdentifierOverridden: Bool?

    @UserDefaultsWrapper(key: .advertisingIdentifierOverride, defaultValue: nil)
    var advertisingIdentifierOverride: String?

    @UserDefaultsWrapper(key: .operationsDomainFromConfig, defaultValue: nil)
    var operationsDomainFromConfig: String? {
        didSet {
            onDidChange?()
        }
    }

    // MARK: - Deprecated Properties
    
    @UserDefaultsWrapper(key: .shownInAppsIds, defaultValue: nil)
    var shownInAppsIds: [String]?

    @UserDefaultsWrapper(key: .shownInAppsDictionary, defaultValue: [:])
    var shownInappsDictionary: [String: Date]?
}

extension MaestraPersistenceStorage {

    @propertyWrapper
    struct UserDefaultsWrapper<T> {

        enum Key: String {
            case installationId = "MaestraPersistenceStorage-installationId"
            case deviceUUID = "MaestraPersistenceStorage-deviceUUID"
            case apnsToken = "MaestraPersistenceStorage-apnsToken"
            case apnsTokenSaveDate = "MaestraPersistenceStorage-apnsTokenSaveDate"
            case lastInfoUpdateTime = "MaestraPersistenceStorage-lastInfoUpdateTime"
            case deprecatedEventsRemoveDate = "MaestraPersistenceStorage-deprecatedEventsRemoveDate"
            case configurationData = "MaestraPersistenceStorage-configurationData"
            case isNotificationsEnabled = "MaestraPersistenceStorage-isNotificationsEnabled"
            case installationData = "MaestraPersistenceStorage-installationData"
            case firstInitializationDateTime = "MaestraPersistenceStorage-firstInitializationDateTime"
            case shownDatesByInApp = "MaestraPersistenceStorage-shownDatesByInApp"
            case lastInappStateChangeDate = "MaestraPersistenceStorage-lastInappStateChangeDate"
            case handledlogRequestIds = "MaestraPersistenceStorage-handledlogRequestIds"
            case imageLoadingMaxTimeInSeconds = "MaestraPersistenceStorage-imageLoadingMaxTimeInSeconds"
            case needUpdateInfoOnce = "MaestraPersistenceStorage-needUpdateInfoOnce"
            case userVisitCount = "MaestraPersistenceStorage-userVisitCount"
            case configDownloadDate = "MaestraPersistenceStorage-configDownloadDate"
            case versionCodeForMigration = "MaestraPersistenceStorage-versionCodeForMigration"
            case applicationInfoUpdateVersion = "MaestraPersistenceStorage-applicationInfoUpdatedVersion"
            case applicationInstanceId = "MaestraPersistenceStorage-applicationInstanceId"
            case webViewLocalStateVersion = "MaestraPersistenceStorage-webViewLocalStateVersion"
            case webViewLearnedHosts = "MaestraPersistenceStorage-webViewLearnedHosts"
            case embeddedBlockPlaceRecords = "MaestraPersistenceStorage-embeddedBlockPlaceRecords"
            case operationsDomainFromConfig = "MaestraPersistenceStorage-operationsDomainFromConfig"
            case isAdvertisingIdentifierOverridden = "MaestraPersistenceStorage-isAdvertisingIdentifierOverridden"
            case advertisingIdentifierOverride = "MaestraPersistenceStorage-advertisingIdentifierOverride"

            // MARK: - Deprecated Keys
            
            case shownInAppsIds = "MaestraPersistenceStorage-shownInAppsIds"
            case shownInAppsDictionary = "MaestraPersistenceStorage-shownInAppsDictionary"
        }

        private let key: Key
        private let defaultValue: T?

        init(key: Key, defaultValue: T?) {
            self.key = key
            self.defaultValue = defaultValue
        }

        var wrappedValue: T? {
            get {
                let isExists = defaults.isValueExists(forKey: key.rawValue)
                let value = MaestraPersistenceStorage.defaults.value(forKey: key.rawValue) as? T ?? defaultValue
                return isExists ? value : defaultValue
            }
            set {
                MaestraPersistenceStorage.defaults.setValue(newValue, forKey: key.rawValue)
                MaestraPersistenceStorage.defaults.synchronize()
            }
        }
    }
}

fileprivate extension UserDefaults {

    func isValueExists(forKey key: String) -> Bool {
        return object(forKey: key) != nil
    }
}

// MARK: - Install-state probing across stores

extension MaestraPersistenceStorage {

    static var installationDataKey: String {
        UserDefaultsWrapper<String>.Key.installationData.rawValue
    }

    static func isInstalled(in defaults: UserDefaults) -> Bool {
        defaults.object(forKey: installationDataKey) != nil
    }
}

struct AppGroupStorageTransitionReporter {

    private let localDefaults: UserDefaults
    private let sharedDefaults: UserDefaults?

    init(activeDefaults: UserDefaults = MaestraPersistenceStorage.defaults,
         localDefaults: UserDefaults = .standard) {
        self.localDefaults = localDefaults
        self.sharedDefaults = (activeDefaults === localDefaults) ? nil : activeDefaults
    }

    @discardableResult
    func reportIfNeeded() -> Bool {
        guard let sharedDefaults else { return false }
        guard MaestraPersistenceStorage.isInstalled(in: localDefaults),
              MaestraPersistenceStorage.isInstalled(in: sharedDefaults) else { return false }

        Logger.common(
            message: "[Storage] Install state found in BOTH the local fallback store and the "
                + "App Group suite. The device ran in local-storage fallback (App Group "
                + "unavailable) and the App Group has since become available, so the install was "
                + "re-registered on the shared container (deviceUUID stays stable, re-derived from IDFA/IDFV; "
                + "in-app caps/counters reset).",
            level: .info,
            category: .general
        )
        return true
    }
}
