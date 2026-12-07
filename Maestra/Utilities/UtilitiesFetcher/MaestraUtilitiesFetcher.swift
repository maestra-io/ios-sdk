//
//  FetchUtilities.swift
//  Maestra
//
//  Created by Mikhail Barilov on 20.01.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import AdSupport
import AppTrackingTransparency
import UIKit.UIDevice
#if SWIFT_PACKAGE
import SDKVersionProvider
#endif
import MaestraLogger

class MaestraUtilitiesFetcher: UtilitiesFetcher {

    private let appBundle: Bundle = {
        var bundle: Bundle = .main
        prepareBundle(&bundle)
        return bundle
    }()

    private let sdkBundle: Bundle = {
        var bundle = BundleToken.bundle
        prepareBundle(&bundle)
        return bundle
    }()

    var applicationGroupIdentifier: String {
        guard let hostApplicationName = hostApplicationName else {
            Logger.common(message: "[MaestraUtilitiesFetcher] Host application bundle identifier is unavailable", level: .fault, category: .general)
            return ""
        }
        let identifier = AppGroupResolver.prefix + hostApplicationName
        guard let resolved = AppGroupResolver.identifier(forHostBundleId: hostApplicationName) else {
            let message = "App Group '\(identifier)' container is unavailable. "
                + "Enable the App Group capability with this exact value on every target (app + extensions). "
                + "See https://developers.maestra.io/docs/ios-sdk-initialization"
            Logger.common(message: message, level: .fault, category: .general)
            return ""
        }
        if AppGroupResolver.isLegacy(resolved) {
            let message = "Using the legacy App Group '\(resolved)' from '\(AppGroupResolver.legacyAppGroupInfoKey)'. "
                + "Add '\(identifier)' to every target (app + extensions) and keep both so the SDK can move its data."
            Logger.common(message: message, level: .info, category: .general)
        }
        return resolved
    }

    private let advertisingIdentifier: () -> UUID?

    init(advertisingIdentifier: @escaping () -> UUID? = { IDFAFetcher().fetch() }) {
        self.advertisingIdentifier = advertisingIdentifier
    }

    private static func prepareBundle(_ bundle: inout Bundle) {
        if Bundle.main.bundleURL.pathExtension == "appex" {
            let url = bundle.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
            if let otherBundle = Bundle(url: url) {
                bundle = otherBundle
            }
        }
    }

    var appVerson: String? {
        appBundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    }

    var sdkVersion: String? {
        SDKVersionProvider.sdkVersion
    }

    var hostApplicationName: String? {
        appBundle.bundleIdentifier
    }

    func getDeviceUUID(completion: @escaping (String) -> Void) {
        if let uuid = advertisingIdentifier() {
            Logger.common(message: "[MaestraUtilitiesFetcher] IDFA uuid:\(uuid.uuidString)", level: .default, category: .general)
            completion(uuid.uuidString)
        } else {
            IDFVFetcher().fetch(tryCount: 3) { uuid in
                if let uuid = uuid {
                    Logger.common(message: "[MaestraUtilitiesFetcher] IDFVFetcher uuid:\(uuid.uuidString)", level: .default, category: .general)
                    completion(uuid.uuidString)
                } else {
                    let uuid = UUID()
                    completion(uuid.uuidString)
                    Logger.common(message: "[MaestraUtilitiesFetcher] Generated uuid:\(uuid.uuidString)", level: .default, category: .general)
                }
            }
        }
    }
}

private final class BundleToken {
    static let bundle: Bundle = {
    #if SWIFT_PACKAGE
        return Bundle.module
    #else
        return Bundle(for: BundleToken.self)
    #endif
    }()
}
