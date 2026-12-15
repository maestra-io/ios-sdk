//
//  FeatureToggleManager.swift
//  Maestra
//
//  Created by Akylbek Utekeshev on 17.02.2025.
//  Copyright © 2025 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

enum FeatureFlag {
    case shouldSendInAppShowError
    case shouldPrewarmInAppWebView

    var defaultValue: Bool {
        switch self {
        case .shouldSendInAppShowError, .shouldPrewarmInAppWebView:
            return true
        }
    }
}

final class FeatureToggleManager {

    private let lock = NSLock()
    private var featureToggles: Settings.FeatureToggles?

    func applyFeatureToggles(_ featureToggles: Settings.FeatureToggles?) {
        lock.lock()
        self.featureToggles = featureToggles
        lock.unlock()

        let flags: [String] = [
            featureToggles?.shouldSendInAppShowError.map { "MobileSdkShouldSendInAppShowError=\($0)" },
            featureToggles?.shouldPrewarmInAppWebView.map { "MobileSdkShouldPrewarmInAppWebView=\($0)" }
        ].compactMap { $0 }
        Logger.common(
            message: "[FeatureToggles] \(flags)",
            level: .debug,
            category: .inAppMessages
        )
    }

    func isFeatureEnabled(_ feature: FeatureFlag) -> Bool {
        lock.lock()
        let featureToggles = self.featureToggles
        lock.unlock()

        switch feature {
        case .shouldSendInAppShowError:
            return featureToggles?.shouldSendInAppShowError ?? feature.defaultValue
        case .shouldPrewarmInAppWebView:
            return featureToggles?.shouldPrewarmInAppWebView ?? feature.defaultValue
        }
    }
}
