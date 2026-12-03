//
//  NotificationService.swift
//  MaestraNotificationServiceExtension
//
//  Created by Dmitry Erofeev on 30.03.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import UserNotifications
import MaestraNotifications

class NotificationService: UNNotificationServiceExtension {
    
    lazy var maestraService = MaestraNotificationService()
    
    override func didReceive(_ request: UNNotificationRequest, withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void) {
        let userInfo = request.content.userInfo
        
        if maestraService.isMaestraPush(userInfo: userInfo), let maestraPushNotification = maestraService.getMaestraPushData(userInfo: userInfo) {
            Task {
                await saveSwiftDataItem(maestraPushNotification)
            }
        }
        
        maestraService.didReceive(request, withContentHandler: contentHandler)
    }
    
    override func serviceExtensionTimeWillExpire() {
        // Called just before the extension will be terminated by the system.
        // Use this as an opportunity to deliver your "best attempt" at modified content, otherwise the original push payload will be used.
        maestraService.serviceExtensionTimeWillExpire()
    }
    
    @MainActor
    private func saveSwiftDataItem(_ maestraPushNotification: MaestraPushNotification) async {
        let context = SwiftDataManager.shared.container.mainContext

        let push = PushNotification(title: maestraPushNotification.aps?.alert?.title, 
                                    body: maestraPushNotification.aps?.alert?.body,
                                    clickUrl: maestraPushNotification.clickUrl,
                                    imageUrl: maestraPushNotification.imageUrl,
                                    payload: maestraPushNotification.payload,
                                    uniqueKey: maestraPushNotification.uniqueKey)
        let newItem = Item(timestamp: Date(), pushNotification: push)
        
        context.insert(newItem)
        do {
            try context.save()
        } catch {
            print("Failed to save context: \(error.localizedDescription)")
        }
    }
}
