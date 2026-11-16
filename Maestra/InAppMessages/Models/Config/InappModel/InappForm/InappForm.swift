//
//  InappForm.swift
//  Maestra
//
//  Created by vailence on 03.08.2023.
//  Copyright © 2023 Maestra. All rights reserved.
//

import Foundation

struct InAppFormDTO: Decodable, Equatable {
    let variants: [MaestraFormVariantDTO]?
}

struct InAppForm: Decodable, Equatable {
    let variants: [MaestraFormVariant]
}
