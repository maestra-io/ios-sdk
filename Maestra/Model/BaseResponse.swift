//
//  BaseResponse.swift
//  Maestra
//
//  Created by Mikhail Barilov on 18.01.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

class BaseResponse: Decodable {
    var status: Status = .unknown
}
