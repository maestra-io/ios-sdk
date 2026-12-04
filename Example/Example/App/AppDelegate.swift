//
//  AppDelegate.swift
//  Example
//
//  Created by Dmitry Erofeev on 29.03.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Maestra
import UIKit

@main
final class AppDelegate: MaestraAppDelegate {
    
    // https://developers.maestra.io/docs/ios-sdk-initialization
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        super.application(application, didFinishLaunchingWithOptions: launchOptions)

        // Endpoint and domain come from Config/Example.xcconfig; set your own in Config/Local.xcconfig,
        // more details in the readme. You can run the application on the simulator to see In-Apps
        guard let endpoint = Bundle.main.object(forInfoDictionaryKey: "MaestraEndpoint") as? String,
              let domain = Bundle.main.object(forInfoDictionaryKey: "MaestraDomain") as? String else {
            fatalError("MaestraEndpoint/MaestraDomain are missing from Info.plist; check Config/Example.xcconfig.")
        }

        do {
            let maestraSdkConfig = try MaestraConfiguration(
                endpoint: endpoint,
                domain: domain,
                subscribeCustomerIfCreated: true,
                shouldCreateCustomer: true
            )
            Maestra.shared.initialization(configuration: maestraSdkConfig)
        } catch {
            print(error.localizedDescription)
        }
        
        // https://developers.maestra.io/docs/ios-send-push-notifications-appdelegate
        registerForRemoteNotifications()
        
        return true
    }
    
    // https://developers.maestra.io/docs/ios-send-push-notifications-appdelegate
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.list, .badge, .sound, .banner])
    }
    
    // https://developers.maestra.io/docs/ios-sdk-handle-tap
    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // https://developers.maestra.io/docs/ios-sdk-methods
        print("Is maestra notification: \(Maestra.shared.isMaestraPush(userInfo: response.notification.request.content.userInfo))")
        if Maestra.shared.isMaestraPush(userInfo: response.notification.request.content.userInfo),
           let maestraPushNotification = Maestra.shared.getMaestraPushData(userInfo: response.notification.request.content.userInfo),
           let uniqueKey = maestraPushNotification.uniqueKey {
            Maestra.shared.pushClicked(uniqueKey: uniqueKey)
        }
        
        super.userNotificationCenter(center, didReceive: response, withCompletionHandler: completionHandler)
    }
    
    // https://developers.maestra.io/docs/ios-send-push-notifications-appdelegate
    func registerForRemoteNotifications() {
        UNUserNotificationCenter.current().delegate = self
        DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
            UNUserNotificationCenter.current().requestAuthorization(options: [ .alert, .sound, .badge]) { granted, error in
                print("Permission granted to allow local and remote notifications for your app: \(granted)")
                if let error = error {
                    print("NotificationsRequestAuthorization failed with error: \(error.localizedDescription)")
                }
                Maestra.shared.refreshNotificationPermissionStatus()
            }
        }
    }
}

