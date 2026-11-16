//
//  Channel.swift
//  Maestra
//
//  Created by Ihor Kandaurov on 21.05.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

public enum Channel: String, UnknownCodable {
    case email = "Email"
    case sms = "Sms"
    case viber = "Viber"
    case webPush = "WebPush"
    case mobilePush = "MobilePush"
    case unknown
}
