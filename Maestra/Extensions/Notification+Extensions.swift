//
//  Notification+Extensions.swift
//  Maestra
//
//  Created by Sergei Semko on 4/28/24.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation

extension Notification.Name {
    static let initializationCompleted = Notification.Name("MaestraNotification-initializationCompleted")
    static let shouldDiscardInapps = Notification.Name("MaestraNotification-shouldDiscardInapps")
    static let mobileConfigDownloaded = Notification.Name("MaestraNotification-mobileConfigDownloaded")

    static let mobileConfigDownloadConcluded = Notification.Name("MaestraNotification-mobileConfigDownloadConcluded")

    static let inappSessionChecked = Notification.Name("MaestraNotification-inappSessionChecked")

    static let inAppOperationOccurred = Notification.Name("MaestraNotification-inAppOperationOccurred")
    static let receivedPushTokenKeepaliveFromTheMobileConfig = Notification.Name("MaestraNotification-receivedPushTokenKeepaliveFromTheMobileConfig")
}
