//
//  NotificationViewController.swift
//  MaestraNotificationContentExtension
//
//  Created by Dmitry Erofeev on 31.03.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import UIKit
import UserNotifications
import UserNotificationsUI
import MaestraNotifications

class NotificationViewController: UIViewController, UNNotificationContentExtension {
    
    lazy var maestraService = MaestraNotificationService()
    
    func didReceive(_ notification: UNNotification) {
        maestraService.didReceive(notification: notification, viewController: self, extensionContext: extensionContext)
    }
}
