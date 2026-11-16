//
//  PromotionResponse.swift
//  Maestra
//
//  Created by lbr on 08.06.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation

open class PromotionResponse: Codable {
    public let ids: IDS?
    public let name: String?
    public let type: PromotionTypeResponse?
}
