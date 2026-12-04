//
//  MaestraPushNotification.swift
//  MaestraNotifications
//
//  Created by Sergei Semko on 8/15/24.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation

public protocol MaestraPushNotificationProtocol {
    func isMaestraPush(userInfo: [AnyHashable: Any]) -> Bool
    func getMaestraPushData(userInfo: [AnyHashable: Any]) -> MaestraPushNotification?
}

// MARK: - MaestraPushNotificationProtocol

extension MaestraNotificationService: MaestraPushNotificationProtocol {

    public func isMaestraPush(userInfo: [AnyHashable: Any]) -> Bool {
        let message = "[NotificationServiceChecker] \(#function)"
        return pushValidator?.isValid(item: userInfo) ?? false
    }

    public func getMaestraPushData(userInfo: [AnyHashable: Any]) -> MaestraPushNotification? {
        let message = "[NotificationServiceChecker] \(#function)"
        return NotificationFormatter.formatNotification(userInfo)
    }
}
