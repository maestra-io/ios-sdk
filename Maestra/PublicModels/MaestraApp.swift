//
//  MaestraApp.swift
//  Maestra
//
//  Created by Akylbek Utekeshev on 08.10.2025.
//  Copyright © 2025 Maestra. All rights reserved.
//

import Foundation
import UIKit

@available(iOS 11.0, *)
public final class MaestraApp {

    @discardableResult
    public static func configure(launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil, BGTasksNeeded: Bool = true) -> Bool {
        MaestraAppDelegateProxy.configure(launchOptions: launchOptions, BGTasksNeeded: BGTasksNeeded)
        return true
    }
}
