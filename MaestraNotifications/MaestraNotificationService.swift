//
//  MaestraNotificationService.swift
//  Maestra
//
//  Created by Ihor Kandaurov on 26.04.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import UIKit
import UserNotifications
import UserNotificationsUI

@objcMembers
public class MaestraNotificationService: NSObject {

    // MARK: MaestraNotificationServiceProtocol

    public var contentHandler: ((UNNotificationContent) -> Void)?
    public var bestAttemptContent: UNMutableNotificationContent?

    // MARK: Internal properties

    var context: NSExtensionContext?
    var viewController: UIViewController?

    var pushValidator: PushValidator?

    // MARK: Public initializer

    /// Maestra SDK proxy for `NotificationsService` and `NotificationViewController`
    override public init() {
        super.init()
        pushValidator = MaestraPushValidator()
    }
}
