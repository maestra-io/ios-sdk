//
//  AppliedPromotionTypeResponse.swift
//  Maestra
//
//  Created by lbr on 08.06.2021.
//  Copyright © 2021 Maestra. All rights reserved.
//

import Foundation
import MaestraLogger

public enum AppliedPromotionTypeResponse: String, UnknownCodable {
    case discount
    case correctionDiscount
    case deliveryDiscount
    case earnedBonusPoints
    case spentBonusPoints
    case issuedCoupon
    case message
    case preconditionMarker
    case unknown
}
