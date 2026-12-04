//
//  PushNotificationFormatter.swift
//  Maestra
//
//  Created by vailence on 12.02.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation
import NotificationCenter
import MaestraLogger

class NotificationFormatter {
    static func formatNotification(_ userInfo: [AnyHashable: Any]) -> MaestraPushNotification? {
        let strategy = NotificationStrategyFactory.strategy(for: userInfo)
        return strategy.handle(userInfo: userInfo)
    }
}
