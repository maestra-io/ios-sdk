//
//  MaestraPushNotificationModel.swift
//  MaestraNotifications
//
//  Created by Sergei Semko on 8/15/24.
//  Copyright © 2024 Maestra. All rights reserved.
//

import Foundation

public struct MaestraPushNotification: Codable, Sendable {
    public let aps: MaestraAps?
    public let clickUrl: String?
    public let imageUrl: String?
    public let payload: String?
    public let buttons: [MaestraPushNotificationButton]?
    public let uniqueKey: String?

    enum CodingKeys: String, CodingKey {
        case aps, clickUrl, imageUrl, payload, buttons, uniqueKey
    }
}

public struct MaestraAps: Codable, Sendable {
    public let alert: MaestraApsAlert?
    public let sound: String?
    public let mutableContent: Int?
    public let contentAvailable: Int?

    enum CodingKeys: String, CodingKey {
        case alert, sound
        case mutableContent = "mutable-content"
        case contentAvailable = "content-available"
    }
}

public struct MaestraApsAlert: Codable, Sendable {
    public let title: String?
    public let body: String?
}

public struct MaestraPushNotificationButton: Codable, Sendable {
    public let text: String?
    public let url: String?
    public let uniqueKey: String?
}
