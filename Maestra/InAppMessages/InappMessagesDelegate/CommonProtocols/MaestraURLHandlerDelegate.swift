//
//  MaestraURLHandlerDelegate.swift
//  Maestra
//
//  Created by vailence on 05.07.2023.
//  Copyright © 2023 Maestra. All rights reserved.
//

import Foundation
import UIKit
import MaestraLogger

public protocol MaestraURLHandlerDelegate {
    func openURL(_ url: URL?)
}

public extension MaestraURLHandlerDelegate {
    func openURL(_ url: URL?) {
        guard let url = url, UIApplication.shared.canOpenURL(url) else {
            Logger.common(message: "[URLHandlerDelegate] The URL `\(String(describing: url?.absoluteString ?? "null"))` does not exist or is invalid.", category: .inAppMessages)
            return
        }

        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
}
