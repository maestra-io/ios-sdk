//
//  MaestraPayloadCopierDelegate.swift
//  Maestra
//
//  Created by vailence on 05.07.2023.
//  Copyright © 2023 Maestra. All rights reserved.
//

import Foundation
import UIKit

public protocol MaestraPayloadCopierDelegate {
    func copyPayload(_ payload: String)
}

public extension MaestraPayloadCopierDelegate {
    func copyPayload(_ payload: String) {
        if !payload.isEmpty, payload.isPlainString() {
            UIPasteboard.general.string = payload
        }
    }
}
