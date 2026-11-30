//
//  Validator.swift
//  MaestraNotifications
//
//  Created by Sergei Semko on 8/15/24.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation

protocol PushValidator {
    func isValid(item: [AnyHashable: Any]) -> Bool
}

final class MaestraPushValidator: PushValidator {
    func isValid(item: [AnyHashable: Any]) -> Bool {
        guard NotificationFormatter.formatNotification(item) != nil else {
            return false
        }
        return true
    }
}
