//
//  TEmpFetcher.swift
//  MaestraLogger
//
//  Created by Akylbek Utekeshev on 07.02.2023.
//  Copyright © 2023 Mikhail Barilov. All rights reserved.
//

import Foundation

class MaestraLoggerUtilitiesFetcher {

    let appBundle: Bundle = {
        var bundle: Bundle = .main
        prepareBundle(&bundle)
        return bundle
    }()

    var applicationGroupIdentifier: String? {
        guard let hostApplicationName = hostApplicationName else {
            return nil
        }
        return AppGroupResolver.identifier(forHostBundleId: hostApplicationName)
    }

    init() {}

    private static func prepareBundle(_ bundle: inout Bundle) {
        if Bundle.main.bundleURL.pathExtension == "appex" {
            let url = bundle.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
            if let otherBundle = Bundle(url: url) {
                bundle = otherBundle
            }
        }
    }

    var hostApplicationName: String? {
        appBundle.bundleIdentifier
    }
}
