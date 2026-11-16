//
//  OperationResponseType.swift
//  Maestra
//
//  Created by Ihor Kandaurov on 26.05.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

public protocol OperationResponseType: Codable {
    var status: Status { get }
}
