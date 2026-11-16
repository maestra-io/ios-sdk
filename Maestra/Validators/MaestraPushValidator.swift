//
//  MaestraPushValidator.swift
//  Maestra
//
//  Created by vailence on 09.02.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation
import UserNotifications
import MaestraLogger

class MaestraPushValidator: Validator {

    typealias T = [AnyHashable: Any]

    func isValid(item: [AnyHashable: Any]) -> Bool {
        guard NotificationFormatter.formatNotification(item) != nil else {
            Logger.common(message: "MaestraPushValidator: Failed to convert item to Maestra push model. Validation failed.", level: .error, category: .notification)
            return false
        }

        Logger.common(message: "MaestraPushValidator: Successfully validated Maestra push model.", level: .info, category: .notification)
        return true
    }
}
