//
//  UsageServiceStatusResponse.swift
//  Maestra
//
//  Created by lbr on 08.06.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

public enum UsageServiceStatusResponse: String, UnknownCodable {
    case available, unavailable, unknown
}
