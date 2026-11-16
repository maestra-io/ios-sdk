//
//  MaestraDelegate.swift
//  Maestra
//
//  Created by Mikhail Barilov on 19.01.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation

protocol MaestraDelegate: AnyObject {
    func maestra(_ maestra: Maestra, failedWithError error: Error)
}
