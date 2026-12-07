//
//  UDIDRepository.swift
//  Maestra
//
//  Created by Maksim Kazachkov on 02.02.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import AdSupport
import AppTrackingTransparency

struct IDFAFetcher {
    func fetch() -> UUID? {
        if #available(iOS 14, *) {
            switch ATTrackingManager.trackingAuthorizationStatus {
            case .authorized:
                return extract()
            default:
                return nil
            }
        } else {
            guard ASIdentifierManager.shared().isAdvertisingTrackingEnabled else {
                return nil
            }
            return extract()
        }
    }

    private func extract() -> UUID? {
        let udid = ASIdentifierManager.shared().advertisingIdentifier
        guard isValid(udid: udid.uuidString) else {
            return nil
        }
        return udid
    }

    private func isValid(udid: String) -> Bool {
        return UDIDValidator(udid: udid).evaluate()
    }
}

/// Resolves the IDFA the SDK uses: the app's value from `Maestra.setAdvertisingIdentifier(_:)`
/// once it has been called, otherwise the SDK's own `IDFAFetcher` read.
struct AdvertisingIdentifierProvider {
    let persistenceStorage: PersistenceStorage
    var fetchIDFA: () -> UUID? = { IDFAFetcher().fetch() }

    func advertisingIdentifier() -> UUID? {
        guard persistenceStorage.isAdvertisingIdentifierOverridden == true else {
            return fetchIDFA()
        }
        return persistenceStorage.advertisingIdentifierOverride.flatMap(UUID.init(uuidString:))
    }

    func setOverride(_ identifier: UUID?) {
        // Without tracking consent iOS returns the all-zeros UUID instead of nil.
        let validIdentifier = identifier.flatMap { UDIDValidator(udid: $0.uuidString).evaluate() ? $0 : nil }
        persistenceStorage.advertisingIdentifierOverride = validIdentifier?.uuidString
        persistenceStorage.isAdvertisingIdentifierOverridden = true
    }
}
