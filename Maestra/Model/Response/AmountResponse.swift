//
//  AmountResponse.swift
//  Maestra
//
//  Created by lbr on 08.06.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

open class AmountResponse: Codable {
    public let type: AmountTypeResponse?
    public let value: Double?
}
